{ self, ... }:
let
  module-name = "theme";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, osConfig, ... }:
    let
      inherit (lib) mkDefault mkIf;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [ self.modules.generic.theme ];

      config.theme = mkIf (osConfig ? theme) (mkDefault osConfig.theme);
    };
}
