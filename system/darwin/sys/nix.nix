{ self, ... }:
let
  module-name = "nix-conf";
  module-class = "darwin";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionals optionalAttrs;
      cfg = config.sys.nix;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [ self.modules.generic.nix-conf ];

      nix.optimise.automatic = optionals cfg.gc.enable true;
      nix.optimise.interval = optionalAttrs cfg.gc.enable { Weekday = 1; };

      nix.gc.automatic = optionals cfg.gc.enable true;
      nix.gc.interval = optionalAttrs cfg.gc.enable { Weekday = 1; };
    };
}
