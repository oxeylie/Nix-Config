{ config, ... }:
let
  inherit (config.lib.options) isDefAndRespects strToOpt;
in
{
  flake.modules.nixos.console =
    { lib, config, ... }:
    let
      inherit (lib) optionals;
      theme = config.theme;
      theme-enabled = isDefAndRespects (strToOpt "theme.enable") config (v: v);
      theme-lib = config.lib.theme;

      base16-theme = map (v: theme-lib.hexColorToHexValue v) (
        with theme.colors;
        [
          "#000000"
          colors.red
          colors.green
          colors.yellow
          colors.blue
          colors.purple
          colors.cyan
          text.primary
          text.muted
          colors_variant.red
          colors_variant.green
          colors_variant.yellow
          colors_variant.blue
          colors_variant.purple
          colors_variant.cyan
          text.primary
        ]
      );
    in
    {
      console = {
        keyMap = "fr";
        colors = optionals theme-enabled base16-theme;
      };
    };
}
