{ self, ... }: {
  flake.modules.darwin.sys-conf =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.sys;
      inherit (lib)
        mkOption
        types
        mkIf
        optionalString
        mkForce
        ;
    in
    {
      imports = [
        self.modules.generic.sys-conf
      ];

      options.sys = {
        darwin.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable configuration of darwin options";
        };
        external-drive = {
          enable = mkOption {
            type = types.bool;
            default = true;
            description = "Enable linking of external-drive";
          };
          path = mkOption {
            type = types.str;
            default = "";
            description = "Mount point for the shared disk";
          };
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
          # Needed For Home-Manager
          home = "/Users/${config.sys.main-user}";
          gid = 20;
        };
        system.primaryUser = config.sys.main-user;

        # Activation scripts
        system.activationScripts.applications.text =
          let
            env = pkgs.buildEnv {
              name = "system-applications";
              paths = config.environment.systemPackages;
              pathsToLink = [ "/Applications" ];
            };
          in
          mkForce ''
            # Set up applications.
            echo "setting up /Applications..." >&2
            rm -rf /Applications/Nix\ Apps
            mkdir -p /Applications/Nix\ Apps
            find ${env}/Applications -maxdepth 1 -type l -exec readlink '{}' + |
            while read -r src; do
              app_name=$(basename "$src")
              echo "copying $src" >&2
              ${pkgs.mkalias}/bin/mkalias "$src" "/Applications/Nix Apps/$app_name"
            done
          ''
          + optionalString cfg.external-drive.enable ''
            rm -rf /Applications/External\ Apps
            mkdir -p /Applications/External\ Apps
            find ${cfg.external-drive.path}/Applications -maxdepth 1 -type d -name '*.app' |
            while read -r src; do
              app_name=$(basename "$src")
              echo "copying $src" >&2
              ${pkgs.mkalias}/bin/mkalias "$src" "/Applications/External Apps/$app_name"
            done
          '';

        system.activationScripts.postActivation.text = lib.mkAfter ''
          echo -e "Running postActivation scripts…" >&2
          mdutil -i off -V /nix # Ensure spotlight is turned off for nix-store
        '';
      };
    };
}
