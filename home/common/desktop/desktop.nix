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
        ;
      cfg = config.desktop;
    in
    {
      imports =
        optionals (_class == "hm-nixos") [ self.modules.hm-nixos.plasma ]
        ++ optionals (_class == "hm-darwin") [ self.modules.hm-darwin.yabai ];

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
        type = mkOption {
          type = types.nullOr (types.enum (if (_class == "hm-nixos") then [ "plasma" ] else [ "yabai" ]));
          default = null;
          description = "Set which desktop manager should be used";
        };
      };

      config =
        optionalAttrs (_class == "hm-nixos") {
          desktop.plasma.enable = cfg.type == "plasma";
        }
        // optionalAttrs (_class == "hm-darwin") {
          desktop.yabai.enable = cfg.type == "yabai";
        };
    };
in
{
  flake.modules = lib.genAttrs [ "hm-darwin" "hm-nixos" ] (_: {
    desktop = module;
  });
}
