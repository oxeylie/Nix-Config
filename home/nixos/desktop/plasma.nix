{ inputs, config, ... }:
let
  inherit (config.lib.options) isDefAndRespects strToOpt;
in
{
  flake.modules.homeManager.plasma =
    {
      pkgs,
      lib,
      osConfig,
      config,
      ...
    }:
    let
      inherit (lib)
        mkOption
        types
        mkIf
        mkMerge
        optionalAttrs
        optionals
        ;
      plasma-enabled = isDefAndRespects (strToOpt "wm.plasma.enable") osConfig (v: v);
      theme-enabled = isDefAndRespects (strToOpt "theme.enable") config (v: v);

      cfg = config.desktop;
      theme = config.theme;
      theme-lib = config.lib.theme;

      plasma-theme =
        let
          hexRGBstr = hex-code: theme-lib.RGBStringSep "," (theme-lib.hexToRGB hex-code);
          attrHexRGBstr = builtins.mapAttrs (_: hex-code: hexRGBstr hex-code);
          colors = {
            accent = hexRGBstr theme.colors.accent;
            text = attrHexRGBstr theme.colors.text;
            colors = attrHexRGBstr theme.colors.colors;
            colors_variant = attrHexRGBstr theme.colors.colors_variant;
            backgrounds = attrHexRGBstr theme.colors.backgrounds;
          };

          title_bar = {
            active = {
              background = colors.backgrounds.base;
              text = colors.text.primary;
              secondary = colors.text.subtle;
            };
            inactive = {
              background = colors.backgrounds.overlay;
              text = colors.text.subtle;
              secondary = colors.text.muted;
            };
          };
          header = {
            background = colors.backgrounds.base;
            text = colors.text.primary;
          };
          window = {
            background = colors.backgrounds.base;
            text = colors.text.primary;
          };
          view = {
            background = colors.backgrounds.surface;
            text = colors.text.primary;
          };
          tooltip = {
            background = colors.backgrounds.overlay;
            text = colors.text.subtle;
          };
          button = {
            background = colors.backgrounds.highlight_med;
            text = colors.text.primary;
          };
          selection = {
            background = colors.accent;
            text = colors.text.primary;
          };
          focus = {
            hover = colors.accent;
            active = theme-lib.RGBStringSep "," (
              theme-lib.darkenRGB 0.2 (theme-lib.hexToRGB theme.colors.accent)
            );
          };
          generic-colors = {
            text = {
              normal = colors.text.primary;
              link = colors.colors.blue;
              visited = colors.colors.purple;
              active = colors.colors_variant.blue;
              inactive = colors.text.muted;
              negative = colors.colors.red;
              neutral = colors.colors.orange;
              positive = colors.colors.green;
            };
            background = {
              normal = colors.backgrounds.base;
              alternate = colors.backgrounds.overlay;
            };
          };
          accent = colors.accent;
        in
        {
          "General" = {
            AccentColor = accent;
            LastUsedCustomAccentColor = accent;
          };
          "Colors:Button" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = button.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            ForegroundActive = generic-colors.text.active;
            ForegroundInactive = generic-colors.text.inactive;
            ForegroundLink = generic-colors.text.link;
            ForegroundNegative = generic-colors.text.negative;
            ForegroundNeutral = generic-colors.text.neutral;
            ForegroundNormal = button.text;
            ForegroundPositive = generic-colors.text.positive;
            ForegroundVisited = generic-colors.text.visited;
          };
          "Colors:Complementary" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = generic-colors.background.normal;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            ForegroundActive = generic-colors.text.active;
            ForegroundInactive = generic-colors.text.inactive;
            ForegroundLink = generic-colors.text.link;
            ForegroundNegative = generic-colors.text.negative;
            ForegroundNeutral = generic-colors.text.neutral;
            ForegroundNormal = generic-colors.text.normal;
            ForegroundPositive = generic-colors.text.positive;
            ForegroundVisited = generic-colors.text.visited;
          };
          "Colors:Header" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = header.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            ForegroundActive = generic-colors.text.active;
            ForegroundInactive = generic-colors.text.inactive;
            ForegroundLink = generic-colors.text.link;
            ForegroundNegative = generic-colors.text.negative;
            ForegroundNeutral = generic-colors.text.neutral;
            ForegroundNormal = header.text;
            ForegroundPositive = generic-colors.text.positive;
            ForegroundVisited = generic-colors.text.visited;
          };
          "Colors:Header/Inactive" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = window.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            ForegroundActive = generic-colors.text.active;
            ForegroundInactive = generic-colors.text.inactive;
            ForegroundLink = generic-colors.text.link;
            ForegroundNegative = generic-colors.text.negative;
            ForegroundNeutral = generic-colors.text.neutral;
            ForegroundNormal = header.text;
            ForegroundPositive = generic-colors.text.positive;
            ForegroundVisited = generic-colors.text.visited;
          };
          "Colors:Selection" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = selection.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            foregroundactive = generic-colors.text.active;
            foregroundinactive = generic-colors.text.inactive;
            foregroundlink = generic-colors.text.link;
            foregroundnegative = generic-colors.text.negative;
            foregroundneutral = generic-colors.text.neutral;
            foregroundnormal = selection.text;
            foregroundpositive = generic-colors.text.positive;
            foregroundvisited = generic-colors.text.visited;
          };
          "Colors:Tooltip" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = tooltip.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            foregroundactive = generic-colors.text.active;
            foregroundinactive = generic-colors.text.inactive;
            foregroundlink = generic-colors.text.link;
            foregroundnegative = generic-colors.text.negative;
            foregroundneutral = generic-colors.text.neutral;
            foregroundnormal = tooltip.text;
            foregroundpositive = generic-colors.text.positive;
            foregroundvisited = generic-colors.text.visited;
          };
          "Colors:View" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = view.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            foregroundactive = generic-colors.text.active;
            foregroundinactive = generic-colors.text.inactive;
            foregroundlink = generic-colors.text.link;
            foregroundnegative = generic-colors.text.negative;
            foregroundneutral = generic-colors.text.neutral;
            foregroundnormal = view.text;
            foregroundpositive = generic-colors.text.positive;
            foregroundvisited = generic-colors.text.visited;
          };
          "Colors:Window" = {
            BackgroundAlternate = generic-colors.background.alternate;
            BackgroundNormal = window.background;
            DecorationFocus = focus.active;
            DecorationHover = focus.hover;
            foregroundactive = generic-colors.text.active;
            foregroundinactive = generic-colors.text.inactive;
            foregroundlink = generic-colors.text.link;
            foregroundnegative = generic-colors.text.negative;
            foregroundneutral = generic-colors.text.neutral;
            foregroundnormal = window.text;
            foregroundpositive = generic-colors.text.positive;
            foregroundvisited = generic-colors.text.visited;
          };
          "WM" = {
            activeBackground = title_bar.active.background;
            activeBlend = title_bar.active.text;
            activeForeground = title_bar.active.secondary;
            inactiveBackground = title_bar.inactive.background;
            inactiveBlend = title_bar.inactive.text;
            inactiveForeground = title_bar.inactive.secondary;
          };
        };
    in
    {
      # Guard import of options behind availability of plasma
      imports = optionals plasma-enabled [
        inputs.plasma-manager.homeModules.plasma-manager
      ];

      options.desktop = {
        plasma.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enables configuration of plasma desktop";
        };
      };

      config = optionalAttrs plasma-enabled (mkMerge [
        (mkIf cfg.plasma.enable {
          programs.plasma = {
            enable = true;
            configFile.kdeglobals = optionalAttrs theme-enabled plasma-theme;
            workspace = {
              lookAndFeel = "org.kde.breezedark.desktop";
              theme = "breeze-dark";
              cursor = {
                theme = "breeze_cursors";
                size = 20;
              };
              soundTheme = "ocean";
              wallpaper = "${config.desktop.wallpaper}";
            };

            kscreenlocker.appearance.wallpaper = "${config.desktop.wallpaper}";

            fonts = {
              general = {
                family = "JetBrains Mono";
                pointSize = 12;
              };
            };

            configFile.kwinrc.Plugins.slidebackEnabled = true;
            configFile.kwinrc.Plugins.translucencyEnabled = true;
            configFile.kwinrc."Effect-translucency" = {
              Inactive = 93;
              MoveResize = 97;
            };

            panels =
              let
                lenSpacer = len: {
                  name = "org.kde.plasma.panelspacer";
                  config.General = {
                    expanding = false;
                    length = len;
                  };
                };
                spacer = "org.kde.plasma.panelspacer";
              in
              [
                {
                  location = "top";
                  floating = true;
                  hiding = "windowsbelow";
                  height = 30;
                  opacity = "translucent";
                  widgets = [
                    ## App launcher
                    (lenSpacer 5)
                    {
                      kickoff = {
                        sortAlphabetically = true;
                        icon = "nix-snowflake-white";
                      };
                    }
                    ## Workspaces
                    (lenSpacer 5)
                    {
                      name = "org.kde.plasma.pager";
                      config.General.showWindowIcons = true;
                    }
                    "org.kde.plasma.marginsseparator"
                    (lenSpacer 8)
                    ## Appname
                    {
                      applicationTitleBar = {
                        behavior = {
                          activeTaskSource = "activeTask";
                        };
                        layout = {
                          elements = [
                            "windowIcon"
                            "windowTitle"
                          ];
                          horizontalAlignment = "left";
                          showDisabledElements = "deactivated";
                          verticalAlignment = "center";
                        };
                        windowTitle = {
                          font = {
                            bold = false;
                            fit = "fixedSize";
                            size = 12;
                          };
                          hideEmptyTitle = true;
                          source = "appName";
                        };
                      };
                    }
                    {
                      name = "org.kde.plasma.appmenu";
                      config.Appearance.compactView = true;
                    }
                    spacer
                    ## Controls
                    "org.kde.plasma.marginsseparator"
                    {
                      systemTray.items = {
                        shown = [
                          "org.kde.plasma.volume"
                          "org.kde.plasma.networkmanagement"
                          "org.kde.plasma.bluetooth"
                          "org.kde.plasma.battery"
                          "org.kde.plasma.brightness"
                          "org.kde.clipboard"
                        ];
                        hidden = [
                          "org.kde.mercuro.contact.applet"
                        ];
                      };
                    }
                    "org.kde.plasma.marginsseparator"
                    {
                      name = "org.kde.plasma.digitalclock";
                    }
                    (lenSpacer 5)
                  ];
                }
                {
                  location = "bottom";
                  hiding = "dodgewindows";
                  lengthMode = "fit";
                  opacity = "translucent";
                  floating = true;
                  widgets = [
                    {
                      # TODO: Affiliate to desktop.dock option
                      iconTasks = {
                        launchers = [
                          "applications:systemsettings.desktop"
                          "applications:org.kde.dolphin.desktop"
                          "file://${config.home.profileDirectory}/share/applications/Alacritty.desktop"
                          "applications:org.kde.kate.desktop"
                          "file://${config.home.profileDirectory}/share/applications/firefox.desktop"
                        ];
                      };
                    }
                    (lenSpacer 5)
                    "org.kde.plasma.trash"
                  ];
                }
              ];

            desktop.widgets = [ ];

            kwin.virtualDesktops.names = [
              "Desktop 1"
              "Desktop 2"
              "Desktop 3"
            ];
          };
        })
        (mkIf (config.desktop.user-picture != null) {
          home.file.".face.icon".source = config.desktop.user-picture;

          home.activation.sddmFaceAcl = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            ${pkgs.acl}/bin/setfacl -m u:sddm:x "$HOME"
          '';
        })
      ]);
    };
}
