{ self, ... }:
let
  module-name = "desktop";
  module-class = "homeManager";
in
{
  flake.modules.homeManager.${module-name} =
    {
      osClass,
      lib,
      config,
      ...
    }:
    let
      inherit (lib)
        optionals
        mkOption
        types
        optionalAttrs
        genAttrs
        ;
      cfg = config.desktop;
    in
    {
      key = "${module-class}-${module-name}";

      imports =
        optionals (osClass == "nixos") [ self.modules.homeManager.plasma ]
        ++ optionals (osClass == "darwin") [ self.modules.homeManager.yabai-skhd ];

      options.desktop = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable window/desktop-manager";
        };
        wallpaper = mkOption {
          type = types.nullOr types.path;
          default = config.theme.wallpaper or null;
          description = "Set user wallpaper";
        };
        user-picture = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Set user profile picture";
        };
        padding =
          genAttrs
            [
              "windows"
              "bar-top"
              "bar-bottom"
              "left"
              "right"
              "top"
              "bottom"
            ]
            (
              name:
              mkOption {
                type = types.int;
                default =
                  if (lib.hasInfix "bar" name) then
                    0
                  else if (lib.hasInfix "window" name) then
                    4
                  else
                    6;
                description = "Set padding in pixels";
              }
            );
        type = mkOption {
          type = types.nullOr (types.enum (if (osClass == "nixos") then [ "plasma" ] else [ "yabai-skhd" ]));
          default = null;
          description = "Set which desktop manager should be used";
        };
      };

      config =
        optionalAttrs (osClass == "nixos") {
          desktop.plasma.enable = cfg.type == "plasma";
        }
        // optionalAttrs (osClass == "darwin") {
          desktop.yabai-skhd.enable = cfg.type == "yabai-skhd";
        };
    };
}
