{ self, ... }: {
  flake.modules.hm-darwin.prismlauncher =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkIf optionalAttrs;
      cfg = config.hm;

      prismlauncher-theme =
        let
          colors = config.theme.colors;
          check = test_value: fallback: if test_value != null then test_value else fallback;
        in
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
        };
    in
    {
      imports = [ self.modules.hm-generic.home ];

      config = mkIf cfg.gui.enable {
        home.packages = [ pkgs.prismlauncher ];
        home.file = optionalAttrs config.theme.enable {
          "Library/Application Support/PrismLauncher/themes/custom-theme/theme.json".text =
            prismlauncher-theme;
        };
      };
    };
}
