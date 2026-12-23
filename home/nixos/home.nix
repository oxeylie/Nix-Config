{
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
      hm.fastfetch = optionalAttrs (config ? hm.fastfetch) { os-string = ''|\|ixOS  ''; };

      home.packages = optionals config.home-config.gui [
        pkgs.deskflow
        pkgs.gimp
      ];
    };
}
