{ ... }:
let
  module-name = "btop";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, ... }:
    let
      inherit (lib) mkDefault;
    in
    {
      key = "${module-class}-${module-name}";

      programs.btop = {
        enable = true;
        settings = {
          color_theme = mkDefault "Default";
          theme_background = false;
          proc_tree = true;
        };
      };
    };
}
