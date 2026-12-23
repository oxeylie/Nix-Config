{ self, ... }: {
  flake.modules.homeManager.nixos-home =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionals optionalAttrs;
    in
    {
      imports = [ self.modules.homeManager.generic-home ];

      hm.fastfetch = optionalAttrs (config ? hm.fastfetch) { os-string = ''|\|ixOS  ''; };

      home.packages = optionals config.hm.gui.enable [
        pkgs.deskflow
        pkgs.gimp
      ];
    };
}
