{ self, ... }: {
  flake.modules.darwin.nix-conf =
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
      imports = [ self.modules.generic.nix-conf ];

      nix.optimise.automatic = optionals cfg.gc.enable true;
      nix.optimise.interval = optionalAttrs cfg.gc.enable { Weekday = 1; };

      nix.gc.automatic = optionals cfg.gc.enable true;
      nix.gc.interval = optionalAttrs cfg.gc.enable { Weekday = 1; };
    };
}
