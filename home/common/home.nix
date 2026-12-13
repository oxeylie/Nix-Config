{ ... }: {
  flake.modules.hm-generic.home =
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
      };
    };
}
