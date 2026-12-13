{ self, ... }: {
  flake.modules.nixos.nix-conf =
    { lib, config, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.nix-conf;
    in
    {
      imports = [
        self.modules.generic.nix-conf
      ];

      options.nix-conf = {
        gc.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Run optimise and gc periodically";
        };
      };

      config = {
        nix.optimise.dates = lib.optionals cfg.gc.enable "24hr";
        nix.gc.dates = lib.optionals cfg.gc.enable "24hr";
      };
    };
}
