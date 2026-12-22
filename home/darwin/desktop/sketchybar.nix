{ inputs, ... }:
let
  module-name = "sketchybar";
	module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      osConfig,
      config,
      ...
    }:
    let
      inherit (lib)
        mkIf
        mkOption
        types
        optionalString
        optionalAttrs
        ;
      cfg = config.desktop.status-bar;
      theme = config.theme;
      safe-theme-name = builtins.toJSON theme.name;

      sketchybar-theme =
        let
          inherit (config.lib.theme)
            hexColorToHexValue
            RGBToHex
            darkenRGB
            hexToRGB
            ;
          colors = theme.colors;
          check = test_value: fallback: if test_value != null then test_value else fallback;
        in
        ''
          _ENV[${safe-theme-name}] = {
            bar = {
              background = function(tpf, tpfunc)
                return tpfunc(0x${RGBToHex (darkenRGB 0.4 (hexToRGB colors.backgrounds.base))}, 200)
              end,
              border = function(tpf, tpfunc)
                return tpfunc(0x808080, tpf - 20)
              end
            },
            text = {
              primary = 0xff${hexColorToHexValue colors.text.primary},
              subtle = 0xff${hexColorToHexValue colors.text.subtle},
              muted = 0xff${hexColorToHexValue colors.text.muted},
            },
            zone = {
              background = function(tpf, tpfunc)
                return tpfunc(0x${hexColorToHexValue colors.backgrounds.overlay}, tpf - 50)
              end,
              border = function(tpf, tpfunc)
                return tpfunc(0x${hexColorToHexValue colors.backgrounds.highlight_med}, tpf - 20)
              end,
              overlay = 0xff${hexColorToHexValue colors.backgrounds.highlight_high}
            },
            colors = {
              red = 0xff${hexColorToHexValue colors.colors.red},
              orange = 0xff${hexColorToHexValue (check colors.colors.orange colors.colors.yellow)},
              yellow = 0xff${hexColorToHexValue colors.colors.yellow},
              blue = 0xff${hexColorToHexValue colors.colors.blue},
              cyan = 0xff${hexColorToHexValue colors.colors.green},
              purple = 0xff${hexColorToHexValue colors.colors.purple},
              black = 0xff${hexColorToHexValue colors.backgrounds.highlight_low}
            }
          }
        '';
    in
    {
      key = "${module-class}-${module-name}";

      options.desktop = {
        status-bar.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable custom status-bar in desktop manager";
        };
      };

      config = mkIf cfg.enable 
        {
          home.packages = with pkgs; [
            sketchybar-app-font
            menubar-cli
            ft-haptic
          ];

          programs.sketchybar = {
            enable = true;
            package = pkgs.sketchybar;
            service = rec {
              enable = true;
              errorLogFile = "/tmp/sketchybar.log";
              outLogFile = errorLogFile;
            };
            configType = "lua";
            config = {
              source = "${inputs.sketchybar-config}";
              recursive = true;
            };
            extraPackages = with pkgs; [
              menubar-cli
              ft-haptic
              imagemagick
              sketchybar-app-font
              nix
              yabai
              jq
            ];
          };

          launchd.agents.sketchybar.config.EnvironmentVariables = mkIf cfg.enable {
            SKETCHYBAR_CONFIG = "${pkgs.writeText "sketchybar-config.lua" (
              ''
                bd_display_groups = {
                  ["Dual External"]       = { icon = "􀨧" },
                  ["Built-in + External"] = { icon = "􂤓" },
                  ["Built-in"]            = { icon = "􁈸" }
                }
                local system_menu_host
                if tonumber(os_version[1]) >= 27 then 
                	system_menu_host = "com.apple.MenuBarAgent"
                else 
                	system_menu_host = "com.apple.controlcenter"
                end
                controls = {
                  { icon = "􀆺", app = system_menu_host, id = "com.apple.menuextra.focusmode" },
                }
                git_key = "${osConfig.sops.secrets."camille/github-token".path}"
              ''
              + optionalString theme.enable ''
                theme = ${safe-theme-name}
                theme_file = "${pkgs.writeText "sketchybar-${lib.strings.sanitizeDerivationName theme.name}.lua" sketchybar-theme}"
              ''
            )}";
          };
       desktop = optionalAttrs (config.desktop ? padding.bar-top) { padding.bar-top = 38; };}
         
      ;
    };
}
