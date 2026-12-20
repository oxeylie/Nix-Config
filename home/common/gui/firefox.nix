{ ... }:
let
  module-name = "firefox";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, config, ... }:
    let
      inherit (lib) mkIf;
      cfg = config.hm;
    in
    {
      key = "${module-class}-${module-name}";

      config.programs.firefox = mkIf (cfg.gui.enable or true) {
        enable = true;
        profiles = {
          "default" = {
            id = 0;
            name = "default";
            isDefault = true;
            settings = {
              "browser.search.defaultenginename" = "Google";
            };
            extensions.force = true;
            search = {
              force = true;
              default = "google";
            };
          };
        };
      };
    };

  # stylix.targets.firefox = {
  #   profileNames = [ "default" ];
  #   colorTheme.enable = true;
  # };
}
