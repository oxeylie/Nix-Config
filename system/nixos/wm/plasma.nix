{
  flake.modules.nixos.plasma =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib)
        mkOption
        types
        mkIf
        optionals
        ;
      cfg = config.wm;
    in
    {
      options.wm.plasma = {
        enable = mkOption {
          type = types.bool;
          default = false;
        };
        additionals.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Adds gui-pkgs alongside KDE";
        };
      };

      config = mkIf cfg.plasma.enable {
        # Xserver for login
        services.xserver = {
          enable = true;
          xkb = {
            layout = "fr";
            variant = "";
          };
        };

        # Enable plasma wm
        services.desktopManager.plasma6.enable = true;
        # See https://github.com/NixOS/nixpkgs/blob/nixos-26.11/nixos/modules/services/desktop-managers/plasma6.nix
        environment.plasma6.excludePackages = optionals (!cfg.plasma.additionals.enable) (
          with pkgs.kdePackages;
          [
            aurorae
            plasma-browser-integration
            plasma-workspace-wallpapers
            konsole
            (lib.getBin qttools)
            ark
            elisa
            gwenview
            okular
            kate
            ktexteditor
            khelpcenter
            dolphin
            baloo-widgets
            dolphin-plugins
            spectacle
            ffmpegthumbs
            krdp
            kconfig
            qtbase
            plasma-keyboard
            qtvirtualkeyboard
            union
          ]
        );

        services.displayManager.sddm = {
          enable = true;
          theme = "breeze";
          wayland.enable = true;
        };

        environment.systemPackages = [
          (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
            [General]
            background=${config.wm.wallpaper}
          '')
        ];

        # TODO: Improve to allow per-user definition

        # services.accounts-daemon.enable = true;
        # systemd.tmpfiles.rules = [
        #   "d /var/lib/AccountsService/icons 0755 root root -"
        #   "d /var/lib/AccountsService/users 0755 root root -"
        #   "L+ /var/lib/AccountsService/icons/${config.users.users.camille.name} - - - - ${./../../resources/oxeylie.jpg}"
        #   "L+ /var/lib/AccountsService/users/${config.users.users.camille.name} - - - - ${pkgs.writeText config.users.users.camille.name ''
        #     [User]
        #     Icon=/var/lib/AccountsService/icons/${config.users.users.camille.name}
        #     SystemAccount=false
        #   ''}"
        # ];
      };
    };
}
