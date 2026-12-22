{ self, ... }:
let
  module-name = "ghostty";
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
      inherit (lib) optionalAttrs;
      theme = config.theme;

      ghostty-theme =
        let
          colors = theme.colors;
        in
        ''
          palette = 0= ${colors.backgrounds.overlay}
          palette = 1= ${colors.colors.red}
          palette = 2= ${colors.colors.green}
          palette = 3= ${colors.colors.yellow}
          palette = 4= ${colors.colors.blue}
          palette = 5= ${colors.colors.purple}
          palette = 6= ${colors.colors.cyan}
          palette = 7= ${colors.text.primary}
          palette = 8= ${colors.text.muted}
          palette = 9= ${colors.colors_variant.red}
          palette = 10= ${colors.colors_variant.green}
          palette = 11= ${colors.colors_variant.yellow}
          palette = 12= ${colors.colors_variant.blue}
          palette = 13= ${colors.colors_variant.purple}
          palette = 14= ${colors.colors_variant.cyan}
          palette = 15= ${colors.text.primary}
          background = ${colors.backgrounds.base}
          foreground = ${colors.text.primary}
          cursor-color = ${colors.text.primary}
          cursor-text = ${colors.backgrounds.base}
          selection-background = ${colors.backgrounds.highlight_med}
          selection-foreground = ${colors.text.primary}
        '';
    in
    {
      key = "${module-class}-${module-name}";

      imports = [ self.modules.homeManager.theme ];

      programs.ghostty = {
        enable = config.hm.gui.enable or true;
        package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
        settings = {
          background-blur = 15;
          background-opacity = 0.85;
          window-padding-x = 5;
          quit-after-last-window-closed = true;
          quick-terminal-position = "center";
          auto-update = "download";
        }
        // optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          keybind = "global:cmd+opt+ctrl+space=toggle_quick_terminal";
        }
        // optionalAttrs theme.enable {
          theme = "${pkgs.writeText "ghostty-theme-${theme.name}" ghostty-theme}";
        };
      };
      # stylix.targets.ghostty.enable = false;
    };
}
