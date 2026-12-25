{
  flake.modules.generic.sys-pkgs =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkOption types;
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
      cfg = config.sys.pkgs;
    in
    {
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
            tack
            git
            screen
            neovim
            gcc
            htop
          ]
          ++ lib.optionals cfg.additionals.enable [
            bindfs
            sshfs
            ntfs3g
            dislocker
          ]
          ++ lib.optionals cfg.gui.enable [
            firefox
            alacritty
            (if isDarwin then ghostty-bin else ghostty)
          ];

        fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];
      };
    };
}
