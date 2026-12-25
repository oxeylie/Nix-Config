{ config, ... }:
let
  inherit (config.lib.options) isDefAndRespects strToOpt;
in
{
  flake.modules.homeManager.alacritty =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionalAttrs mkIf;
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
      cfg = config.hm.pkgs;
      theme-enabled = isDefAndRespects (strToOpt "theme.enable") config (v: v);
      theme = config.theme;

      alacritty-theme-file =
        let
          colors = theme.colors;
        in
        pkgs.writeText "alacritty-theme-${lib.strings.sanitizeDerivationName theme.name}.toml" ''
          [colors.primary]
          background = '${colors.backgrounds.base}'
          foreground = '${colors.text.primary}'
          [colors.cursor]
          text = '${colors.text.primary}'
          cursor = '${colors.backgrounds.highlight_high}'
          [colors.vi_mode_cursor]
          text = '${colors.text.primary}'
          cursor = '${colors.backgrounds.highlight_high}'
          [colors.selection]
          text = '${colors.text.primary}'
          background = '${colors.backgrounds.highlight_med}'
          [colors.normal]
          black = '${colors.backgrounds.overlay}'
          red = '${colors.colors.red}'
          green = '${colors.colors.green}'
          yellow = '${colors.colors.yellow}'
          blue = '${colors.colors.blue}'
          magenta = '${colors.colors.purple}'
          cyan = '${colors.colors.cyan}'
          white = '${colors.text.primary}'
          [colors.bright]
          black = '${colors.text.muted}'
          red = '${colors.colors_variant.red}'
          green = '${colors.colors_variant.green}'
          yellow = '${colors.colors_variant.yellow}'
          blue = '${colors.colors_variant.blue}'
          magenta = '${colors.colors_variant.purple}'
          cyan = '${colors.colors_variant.cyan}'
          white = '${colors.text.primary}'
          [colors.hints]
          start = { foreground = '${colors.text.subtle}', background = '${colors.backgrounds.surface}' }
          end = { foreground = '${colors.text.muted}', background = '${colors.backgrounds.surface}' }
        '';
    in
    {
      config = mkIf (cfg.gui.enable or true) {
        programs.alacritty = {
          enable = true;
          settings = {
            font.size = 11;
            font.normal = {
              family = "JetBrainsMono Nerd Font";
            };
            window = {
              padding = {
                x = 5;
                y = 0;
              };
              opacity = if isDarwin then 1.0 else 0.85;
              blur = true;
            };
          }
          // optionalAttrs isDarwin {
            env.TERMINFO_DIRS = "${config.home.profileDirectory}/share/terminfo:/usr/share/terminfo";
          }
          // optionalAttrs theme-enabled {
            general.import = [ alacritty-theme-file ];
          };
        };
      };
    };
}
