{ config, ... }:
let
  inherit (config.lib.options) isDefAndRespects strToOpt;
in
{
  flake.modules.homeManager.prismlauncher =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkIf optionalAttrs;
      cfg = config.hm.pkgs;
      theme-enabled = isDefAndRespects (strToOpt "theme.enable") config (v: v);
      theme = config.theme;

      prismlauncher-theme =
        let
          colors = theme.colors;
          check = v: fb: if v != null then v else fb;
        in
        {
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
          name = lib.strings.sanitizeDerivationName config.theme.name;
          widgets = if pkgs.stdenv.hostPlatform.isDarwin then "macOS" else "System";
        };
    in
    {
      config = mkIf ((cfg.gui.enable or false) && (cfg.additionals.enable)) {
        programs.prismlauncher = {
          enable = true;
          themes = optionalAttrs theme-enabled {
            ${lib.strings.sanitizeDerivationName theme.name}.theme = prismlauncher-theme;
          };
        };
      };
    };
}
