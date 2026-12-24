{ self, ... }: {
  flake.modules.darwin.sys-conf =
    { lib, config, ... }:
    let
      inherit (lib) mkOption types mkIf;
      cfg = config.sys;
    in
    {
      imports = [ self.modules.generic.sys-conf ];

      options.sys = {
        darwin.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable configuration of darwin options";
        };
      };

      config = mkIf cfg.darwin.enable {
        # Network
        networking = {
          applicationFirewall = {
            enable = true;
            allowSigned = true;
            allowSignedApp = true;
          };
          knownNetworkServices = [
            # networksetup -listallnetworkservices
            "Wi-Fi"
            "iPhone USB"
            "USB 10/100/1000 LAN"
          ];
          dns = [
            "8.8.8.8"
            "1.1.1.1"
            "8.8.8.4"
          ];
          computerName = config.networking.hostName;
        };

        # Devices and Hardware
        security.pam.services.sudo_local.touchIdAuth = true;

        # Users
        users.users.${config.sys.main-user} = {
          home = "/Users/${config.sys.main-user}";
          uid = 501;
          gid = 20;
        };
        system.primaryUser = config.sys.main-user;

        system.activationScripts.postActivation.text = lib.mkAfter ''
          echo -e "Running postActivation scripts…" >&2
          mdutil -i off -V /nix # Ensure spotlight is turned off for nix-store
        '';

        system.stateVersion = 7;
      };
    };
}
