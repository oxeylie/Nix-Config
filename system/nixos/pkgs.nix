{ self, ... }: {
  flake.modules.nixos.sys-pkgs =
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

      environment.systemPackages =
        with pkgs;
        optionals cfg.additionals.enable [
          powertop
        ];
    };
}
