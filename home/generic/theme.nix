{ self, ... }: {
  flake.modules.homeManager.theme =
    { lib, osConfig, ... }:
    let
      inherit (lib) mkDefault mkIf;
    in
    {
      imports = [ self.modules.generic.theme ];

      config.theme = mkIf (osConfig ? theme) (mkDefault osConfig.theme);
    };
}
