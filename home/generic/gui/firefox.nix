{
  flake.modules.homeManager.firefox =
    { lib, config, ... }:
    let
      inherit (lib) mkIf;
      cfg = config.hm;
    in
    {
      programs.firefox = mkIf (cfg.gui.enable or true) {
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
