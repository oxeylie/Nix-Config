{ self, ... }:
{
  flake.modules.darwin.defaults =
    { lib, config, ... }:
    let
      inherit (lib) mkOption types mkIf;
    in
    {
      imports = [
        self.modules.darwin.sys-conf
        self.modules.generic.theme
      ];

      options.sys = {
        defaults.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Configure system defaults";
        };
      };

      config = mkIf config.sys.defaults.enable {
        system.defaults = {
          # Behaviour
          SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;
          loginwindow.GuestEnabled = false;
        };
      };
    };
}
