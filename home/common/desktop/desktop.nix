{ self, lib, ... }:
let
  module =
    {
      _class,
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
      imports =
        optionals (_class == "hm-nixos") [ self.modules.hm-nixos.plasma ]
        ++ optionals (_class == "hm-darwin") [ self.modules.hm-darwin.yabai-skhd ];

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
                default = if (lib.hasInfix "bar" name) then 0 else 5;
                description = "Set padding in pixels";
              }
            );
        type = mkOption {
          type = types.nullOr (types.enum (if (_class == "hm-nixos") then [ "plasma" ] else [ "yabai-skhd" ]));
          default = null;
          description = "Set which desktop manager should be used";
        };
      };

      config =
        optionalAttrs (_class == "hm-nixos") {
          desktop.plasma.enable = cfg.type == "plasma";
        }
        // optionalAttrs (_class == "hm-darwin") {
          desktop.yabai-skhd.enable = cfg.type == "yabai-skhd";
        };
    };
in
{
  flake.modules = lib.genAttrs [ "hm-darwin" "hm-nixos" ] (_: {
    desktop = module;
  });
}
