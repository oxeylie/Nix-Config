{ ... }:
let
  module-name = "generic-home";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkOption types optionals;
      cfg = config.hm;
    in
    {
      key = "${module-class}-${module-name}";

      options.hm = {
        gui.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Install GUI apps for user";
        };
      };

      config = {
        home.packages =
          with pkgs;
          [
            imagemagick
            yt-dlp
            speedtest-go
            mtr
            eza
            viu
            sops
            compiledb
          ]
          ++ optionals cfg.gui.enable [
            audacity
          ];

        home.stateVersion = "27.05";
      };
    };
}
