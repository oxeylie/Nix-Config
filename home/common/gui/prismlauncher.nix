{ self, ... }:
let
  module-name = "prismlauncher";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkIf optionals;
      cfg = config.hm;

      prismlauncher-theme =
        let
          colors = config.theme.colors;
          check = test_value: fallback: if test_value != null then test_value else fallback;
        in
        pkgs.writeTextDir "share/PrismLauncher/themes/custom-theme/theme.json" (
          builtins.toJSON {
            colors = {
              AlternateBase = colors.backgrounds.overlay;
              Base = colors.backgrounds.base;
              BrightText = colors.colors.green;
              Button = "#000000";
              ButtonText = colors.text.primary;
              Highlight = colors.backgrounds.highlight_high;
              HighlightedText = colors.colors.blue;
              Link = colors.colors.purple;
              Text = colors.text.primary;
              ToolTipBase = colors.backgrounds.surface;
              ToolTipText = colors.text.primary;
              Window = colors.backgrounds.base;
              WindowText = colors.text.primary;
              fadeAmount = 0.5;
              fadeColor = colors.text.muted;
            };
            logColors = {
              Launcher = colors.colors.purple;
              Error = check colors.colors.orange colors.colors.red;
              Warning = colors.colors.yellow;
              Debug = colors.colors.green;
              FatalHighlight = colors.colors.red;
              Fatal = check colors.colors.orange colors.colors.yellow;
            };
            name = "theme.name";
            widgets = "macOS";
          }
        );
    in
    {
      key = "${module-class}-${module-name}";

      imports = [ self.modules.homeManager.theme ];

      # TODO: replace by programs.prismlauncher + make it a generic module
      config = mkIf (cfg.gui.enable or true) {
        programs.prismlauncher = {
          enable = true;
          extraPackages = optionals config.theme.enable [ prismlauncher-theme ];
        };
      };
    };
}
