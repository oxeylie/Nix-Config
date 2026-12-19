{ self, ... }: {
  flake.modules.darwin.nix-conf =
    { lib, config, ... }:
    let
      inherit (lib) optionals mkIf;
      cfg = config.nix-conf;
    in
    {
      imports = [
        self.modules.generic.nix-conf
      ];

      nix.optimise.automatic = optionals cfg.gc.enable true;
      nix.optimise.interval = mkIf cfg.gc.enable { Weekday = 1; };

      nix.gc.automatic = optionals cfg.gc.enable true;
      nix.gc.interval = mkIf cfg.gc.enable { Weekday = 1; };
    };
}
