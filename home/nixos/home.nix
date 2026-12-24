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
      cfg = config.hm.pkgs;
    in
    {
      imports = [ self.modules.homeManager.generic-home ];

      hm.fastfetch = optionalAttrs (config ? hm.fastfetch) { os-string = ''|\|ixOS  ''; };

      home.packages =
        with pkgs;
        optionals (cfg.gui.enable && cfg.gui.additionals.enable) [
          kid3
          libreoffice
          ungoogled-chromium
          gimp
        ];
    };
}
