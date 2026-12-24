{ self, ... }: {
  flake.modules.homeManager.desktop =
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
        mkIf
        ;
      cfg = config.desktop;
    in
    {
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

      config = mkIf cfg.enable (
        optionalAttrs (osClass == "nixos") {
          desktop.plasma.enable = cfg.type == "plasma";
        }
        // optionalAttrs (osClass == "darwin") {
          desktop.yabai-skhd.enable = cfg.type == "yabai-skhd";
        }
      );
    };
}
