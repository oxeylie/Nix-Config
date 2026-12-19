{ self, ... }: {
  flake.modules.nixos.nix-conf =
    { lib, config, ... }:
    let
      inherit (lib) optionals;
      cfg = config.nix-conf;
    in
    {
      imports = [
        self.modules.generic.nix-conf
      ];

      config = {
        nix.optimise.dates = optionals cfg.gc.enable "24hr";
        nix.gc.dates = optionals cfg.gc.enable "24hr";
      };
    };
}
