{ self, ... }: {
  flake.modules.homeManager.theme =
    { lib, osConfig, ... }:
    let
      inherit (lib) mkDefault optionalAttrs;
    in
    {
      imports = [ self.modules.generic.theme ];

      config.theme = optionalAttrs (osConfig ? theme) (mkDefault osConfig.theme);
    };
}
