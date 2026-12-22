{ self, ... }:
let
  module-name = "nixos-home";
  module-class = "homeManager";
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
    in
    {
      key = "${module-class}-${module-name}";

      imports = [ self.modules.homeManager.fastfetch ];

      hm.fastfetch.os-string = ''|\|ixOS  '';

      home.packages = optionals config.home-config.gui [
        pkgs.deskflow
        pkgs.gimp
      ];
    };
}
