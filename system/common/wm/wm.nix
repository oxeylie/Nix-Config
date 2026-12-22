{ self, lib, ... }:
let
  module-name = "wm";
  module-class = "generic";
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
      cfg = config.wm;
    in
    {
      key = "${module-class}-${module-name}";

      imports =
        optionals (_class == "nixos") [ self.modules.nixos.plasma ]
        ++ optionals (_class == "darwin") [ self.modules.darwin.yabai ];

      options.wm = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable window/desktop-manager";
        };
        wallpaper = mkOption {
          type = types.nullOr types.path;
          default = config.theme.wallpaper or null;
          description = "Set WM default wallpaper";
        };
        type = mkOption {
          type = types.nullOr (types.enum (if (_class == "nixos") then [ "plasma" ] else [ "yabai" ]));
          default = null;
          description = "Set which desktop manager should be used";
        };
      };

      config =
        optionalAttrs (_class == "nixos") {
          wm.plasma.enable = cfg.type == "plasma";
        }
        // optionalAttrs (_class == "darwin") {
          wm.yabai.enable = cfg.type == "yabai";
        };
    };
in
{
  flake.modules = lib.genAttrs [ "darwin" "nixos" ] (_: {
    ${module-name} = module;
  });
}
