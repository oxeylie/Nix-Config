{ self, ... }: {
  flake.modules.hm-generic.theme =
    { lib, sys-config, ... }:
    let
      inherit (lib) mkDefault mkIf;
    in
    {
      imports = [ self.modules.generic.theme ];

      config.theme = mkIf (sys-config ? theme) (mkDefault sys-config.theme);
    };
}
