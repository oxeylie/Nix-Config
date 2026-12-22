{ self, ... }:
let
  module-name = "sys-pkgs";
  module-class = "generic";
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
      inherit (lib) mkOption types;
      cfg = config.sys.pkgs;
    in
    {
      key = "${module-class}-${module-name}";

      options.sys.pkgs = {
        additionals.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Install additional packages in env";
        };
        gui.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Install gui packages in env";
        };
      };

      config = {
        environment.systemPackages =
          with pkgs;
          [
            git
            screen
            neovim
            gcc
            htop
            tack
          ]
          ++ lib.optionals cfg.additionals.enable [
            bindfs
            sshfs
            ntfs3g
            dislocker
          ]
          ++ lib.optionals cfg.gui.enable [
            alacritty
          ];

        fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];
      };
    };
}
