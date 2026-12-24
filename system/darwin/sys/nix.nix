{ self, ... }: {
  flake.modules.darwin.nix-conf =
    {
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionalAttrs;
      cfg = config.sys.nix;
    in
    {
      imports = [ self.modules.generic.nix-conf ];

      nix.optimise.automatic = cfg.gc.enable;
      nix.optimise.interval = optionalAttrs cfg.gc.enable { Weekday = 1; };

      nix.gc.automatic = cfg.gc.enable;
      nix.gc.interval = optionalAttrs cfg.gc.enable { Weekday = 1; };
    };
}
