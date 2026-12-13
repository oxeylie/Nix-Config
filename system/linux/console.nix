{ self, ... }: {
  flake.modules.nixos.console =
    { lib, config, ... }:
    let
      inherit (lib) optionals;
      theme-cfg = config.sys.theme;
      theme-clrs = theme-cfg.colors;
    in
    {
      import = [
        self.modules.generic.theme
      ];

      config = {
        console = {
          keyMap = "fr";
          colors = optionals theme-cfg.enable (
            map (v: config.lib.theme.hexColorToValue v) (
              with theme-clrs;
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
