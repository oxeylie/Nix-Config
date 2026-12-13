{ self, ... }: {
  flake.modules.nixos.sys-conf =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkOption types;
    in
    {
      import = [
        self.modules.generic.sys-conf
      ];

      options.sys = { };

      config = {
        # Boot
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;

        # Network
        networking = {
          networkmanager.enable = true;
          firewall.allowedTCPPorts = [ 22 ];
          firewall.allowedUDPPorts = [ 22 ];
        };

        services.printing.enable = true;

        # Device & Hardware
        security.rtkit.enable = true;

        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
          wireplumber.enable = true;
        };
        services.pulseaudio.enable = false;

        hardware.bluetooth.enable = true;
        hardware.bluetooth.powerOnBoot = true;

        hardware.graphics.enable = true;

        environment.systemPackages = with pkgs; [
          mesa
          mesa-demos
        ];

        # virtualisation.docker.enable = true;

        # Users
        users = {
          defaultUserShell = pkgs.zsh;
          users.${config.sys.conf.common.main-user} = {
            # hashedPasswordFile = config.sops.secrets.camille-passwd.path;
            extraGroups = [
              "networkmanager"
              "wheel"
            ];
          };
        };

        # Locale
        time.timeZone = "Europe/Paris";

        i18n = {
          defaultLocale = "en_US.UTF-8";
          extraLocales = [
            "en_US.UTF-8/UTF-8"
            "fr_FR.UTF-8/UTF-8"
          ];
          extraLocaleSettings = {
            LC_TIME = "en_DK.UTF-8"; # English text + 24h + YYYY-MM-DD format
            LC_NUMERIC = "fr_FR.UTF-8"; # 1 234 567,89
            LC_MONETARY = "fr_FR.UTF-8"; # € style currency
            LC_MEASUREMENT = "fr_FR.UTF-8"; # Metric units
          };
        };

        # State version, do not change.
        system.stateVersion = "25.05";
      };
    };
}
