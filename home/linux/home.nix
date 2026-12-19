{ self, ... }: {
  flake.modules.hm-linux.home =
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
      imports = [ self.modules.hm-generic.fastfetch ];

      hm.fastfetch.os-string = ''|\|ixOS  '';

      home.packages = optionals config.home-config.gui [
        pkgs.deskflow
        pkgs.gimp
      ];
    };
}
