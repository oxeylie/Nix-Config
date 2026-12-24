{
  flake.modules.homeManager.generic-home =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkOption types optionals;
      cfg = config.hm.pkgs;
    in
    {
      options.hm.pkgs = {
        additionals.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Install additional packages in user environment";
        };
        gui = {
          enable = mkOption {
            type = types.bool;
            default = false;
            description = "Install GUI apps for user";
          };
          additionals.enable = mkOption {
            type = types.bool;
            default = false;
            description = "Install additional heavier gui apps";
          };
        };
      };

      config = {
        home.packages =
          with pkgs;
          [
            eza
            viu
          ]
          ++ optionals cfg.additionals.enable [
            compiledb
            mtr
            speedtest-go
            yt-dlp
            imagemagick
          ]
          ++ optionals cfg.gui.enable (
            [
              deskflow
            ]
            ++ optionals cfg.gui.additionals.enable [
              discord
              audacity
              (if (pkgs.stdenv.hostPlatform.isDarwin) then vlc-bin else vlc)
            ]
          );

        home.stateVersion = "27.05";
      };
    };
}
