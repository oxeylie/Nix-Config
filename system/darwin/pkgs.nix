{ self, ... }: {
  flake.modules.darwin.sys-pkgs =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionals;
      cfg = config.sys.pkgs;
    in
    {
      imports = [ self.modules.generic.sys-pkgs ];

      config.environment.systemPackages =
        with pkgs;
        optionals cfg.additionals.enable [
          nixos-rebuild
          smc-fuzzer
          palera1n
        ]
        ++ optionals cfg.gui.enable [
          betterdisplay
          lulu
        ];
    };
}
