{ self, ... }:
let
  module-name = "nix-conf";
  module-class = "nixos";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, config, ... }:
    let
      inherit (lib) optionals;
      cfg = config.nix-conf;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [
        self.modules.generic.nix-conf
      ];

      config = {
        nix.optimise.dates = optionals cfg.gc.enable "24hr";
        nix.gc.dates = optionals cfg.gc.enable "24hr";
      };
    };
}
