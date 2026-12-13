{ ... }: {
  flake.modules.hm-generic.firefox =
    { config, ... }:
    let
      cfg = config.hm;
    in
    {
      config = {
        programs.firefox = {
          enable = cfg.gui.enable;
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
    };
}
