{ ... }:
let
  module-name = "theme";
  module-class = "generic";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      key = "${module-class}-${module-name}";

      options.theme = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable common theme in config";
        };
        wallpaper = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = lib.literalExpression "./resources/wallpaper.png";
          description = "Theme Wallpaper";
        };
        polarity = mkOption {
          type = types.enum [
            "light"
            "dark"
          ];
          default = "dark";
          description = "Theme polarity, light/dark";
        };
        name = mkOption {
          type = types.str;
          default = "Custom Theme";
          description = "Theme name";
        };
        colors = mkOption {
          type = types.submodule {
            options = {
              accent = mkOption { type = types.str; };
              text = mkOption {
                type = types.submodule {
                  options = {
                    primary = mkOption { type = types.str; };
                    subtle = mkOption { type = types.str; };
                    muted = mkOption { type = types.str; };
                  };
                };
              };
              colors = mkOption {
                type = types.submodule {
                  options = {
                    # Primarly based on ainsi 16-bit colors
                    red = mkOption { type = types.str; };
                    green = mkOption { type = types.str; };
                    yellow = mkOption { type = types.str; };
                    blue = mkOption { type = types.str; };
                    purple = mkOption { type = types.str; };
                    cyan = mkOption { type = types.str; };
                    orange = mkOption { type = types.nullOr types.str; }; # Orange being non-standard, it is nullable
                  };
                };
              };
              colors_variant = mkOption {
                type = types.submodule {
                  options = {
                    # Primarly based on ainsi 16-bit colors
                    red = mkOption { type = types.str; };
                    green = mkOption { type = types.str; };
                    yellow = mkOption { type = types.str; };
                    blue = mkOption { type = types.str; };
                    purple = mkOption { type = types.str; };
                    cyan = mkOption { type = types.str; };
                    orange = mkOption { type = types.nullOr types.str; }; # Orange being non-standard, it is nullable
                  };
                };
              };
              backgrounds = mkOption {
                type = types.submodule {
                  options = {
                    # In increasing order of brightness
                    base = mkOption { type = types.str; };
                    surface = mkOption { type = types.str; };
                    overlay = mkOption { type = types.str; };
                    highlight_low = mkOption { type = types.str; };
                    highlight_med = mkOption { type = types.str; };
                    highlight_high = mkOption { type = types.str; };
                  };
                };
              };
            };
          };
        };
        nvim-theme = mkOption {
          type = types.nullOr (
            types.submodule {
              options = {
                package = mkOption {
                  type = types.package;
                  description = "NVIM theme package";
                };
                name = mkOption {
                  type = types.str;
                  description = "NVIM theme name";
                };
                options = mkOption {
                  type = types.nullOr types.attrs;
                  default = null;
                  description = "NVIM theme options";
                };
              };
            }
          );
          default = null;
        };
        darwin = mkOption {
          type = types.submodule {
            options = {
              accent = mkOption {
                type = types.int;
                default = 0;
                description = "macOS Color accent >=9 will be custom hardware accent, see ref in readme";
              };
            };
          };
        };
      };

      config = {
        lib.theme =
          let
            hexToDecMap = {
              "0" = 0;
              "1" = 1;
              "2" = 2;
              "3" = 3;
              "4" = 4;
              "5" = 5;
              "6" = 6;
              "7" = 7;
              "8" = 8;
              "9" = 9;
              "a" = 10;
              "b" = 11;
              "c" = 12;
              "d" = 13;
              "e" = 14;
              "f" = 15;
            };

            roundInt = f: if f - (builtins.floor f) < 0.5 then builtins.floor f else builtins.ceil f;
          in
          rec {
            hexCharToDec =
              hex:
              let
                inherit (lib) toLower;
                lowerHex = toLower hex;
              in
              if builtins.stringLength hex != 1 then
                throw "Function only accepts a single character."
              else if hexToDecMap ? ${lowerHex} then
                hexToDecMap."${lowerHex}"
              else
                throw "Character ${hex} is not a hexadecimal value.";

            hexColorToHexValue = hex: builtins.substring 1 6 hex;

            RGBToHex = RBG: lib.concatStrings (map (v: lib.toHexString v) RBG);
            hexToRGB = hex: [
              (lib.fromHexString (builtins.substring 0 2 (hexColorToHexValue hex)))
              (lib.fromHexString (builtins.substring 2 2 (hexColorToHexValue hex)))
              (lib.fromHexString (builtins.substring 4 2 (hexColorToHexValue hex)))
            ];

            brightenRBG = factor: rgb: map (c: roundInt (c + (255 - c) * factor)) rgb;
            darkenRGB = factor: rgb: map (c: roundInt (c - c * factor)) rgb;

            RGBtoFloatRGB = map (v: v / 255.0);
            RGBStringSep = sep: rgb: lib.concatStringsSep sep (map (v: toString v) rgb);
          };

        # stylix =
        #   let
        #     base16_scheme = {
        #       system = "base16";
        #       name = cfg.name;
        #
        #       base00 = cfg.colors.backgrounds.base;
        #       base01 = cfg.colors.backgrounds.surface;
        #       base02 = cfg.colors.backgrounds.overlay;
        #       base03 = cfg.colors.text.muted;
        #       base04 = cfg.colors.text.subtle;
        #       base05 = cfg.colors.text.primary;
        #       base06 = cfg.colors.text.primary;
        #       base07 = cfg.colors.backgrounds.highlight_high;
        #       base08 = cfg.colors.colors.red;
        #       base09 = cfg.colors.colors.yellow;
        #       base0A = cfg.colors.colors.cyan;
        #       base0B = cfg.colors.colors.blue;
        #       base0C = cfg.colors.colors.green;
        #       base0D = cfg.colors.colors.purple;
        #       base0E = cfg.colors.colors.yellow;
        #       base0F = cfg.colors.backgrounds.highlight_low;
        #     };
        #   in
        #   {
        #     enable = mkDefault config.common.theme.enable;
        #     base16Scheme = mkDefault base16_scheme;
        #     image = mkDefault config.common.theme.wallpaper;
        #   };
      };
    };
}
