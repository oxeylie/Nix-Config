{ self, ... }: {
  flake.modules.homeManager.nixos-home =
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
      imports = [ self.modules.homeManager.fastfetch ];

      hm.fastfetch.os-string = ''|\|ixOS  '';

      home.packages = optionals config.home-config.gui [
        pkgs.deskflow
        pkgs.gimp
      ];
    };
}
