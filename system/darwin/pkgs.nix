{ self, ... }:
let
  module-name = "sys-pkgs";
  module-class = "darwin";
in
{
  flake.modules.${module-class}.${module-name} =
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
      key = "${module-class}-${module-name}";

      imports = [ self.modules.generic.sys-pkgs ];

      config.environment.systemPackages =
        with pkgs;
        optionals cfg.additionals.enable [
          nixos-rebuild
          smc-fuzzer
          palera1n
        ]
        ++ optionals cfg.gui.enable [
          utm
          iina
        ];
    };
}
