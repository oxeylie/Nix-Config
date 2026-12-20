{ self, ... }:
let
  module-name = "console";
  module-class = "nixos";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, config, ... }:
    let
      inherit (lib) optionals;
      cfg = config.theme;
      theme-lib = config.lib.theme;
      colors = cfg.colors;
    in
    {
      key = "${module-class}-${module-name}";

      import = [
        self.modules.generic.theme
      ];

      config = {
        console = {
          keyMap = "fr";
          colors = optionals cfg.enable (
            map (v: theme-lib.hexColorToValue v) (
              with colors;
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
            )
          );
        };
        # stylix.targets.console.enable = false;
        # stylix.targets.nixos-icons.enable = false;
      };
    };
}
