{ self, ... }:
let
  module-name = "nix-conf";
  module-class = "generic";
in
{
  flake.modules.${module-class}.${module-name} =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [ self.modules.generic.sys-conf ];

      options.sys.nix = {
        gc.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Run optimise and gc periodically";
        };
      };

      config = {
        nix = {
          enable = true;

          registry.system.flake = self;

          settings = {
            experimental-features = [
              "nix-command"
              "flakes"
            ];
            trusted-users = [
              config.sys.main-user
              "root"
            ];
          };

          gc.options = "--delete-older-than 15d";
        };

        system.configurationRevision = self.rev or self.dirtyRev or null;
      };
    };
}
