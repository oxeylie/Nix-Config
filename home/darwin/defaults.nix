{ config, ... }:
let
  inherit (config.lib.options) isDefAndRespects strToOpt;
in
{
  flake.modules.homeManager.defaults =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib)
        mkOption
        types
        mkIf
        optionalAttrs
        mapAttrs'
        nameValuePair
        ;
      theme-enabled = isDefAndRespects (strToOpt "theme.enable") config (v: v);

      theme = config.theme;
      theme-lib = config.lib.theme;
      cfg = config.hm.defaults;

      # See https://github.com/nix-darwin/nix-darwin/blob/master/modules/system/defaults-write.nix
      domain-match = {
        windowmanager = "com.apple.WindowManager";
        trackpad = "com.apple.AppleMultitouchTrackpad";
        finder = "com.apple.finder";
        dock = "com.apple.dock";
        loginwindow = "com.apple.loginwindow";
        controlcenter = "${config.home.homeDirectory}/Library/Preferences/ByHost/com.apple.controlcenter";
      };

      mapDomain = mapAttrs' (
        domain: attrs:
        nameValuePair (if (domain-match ? ${domain}) then domain-match.${domain} else domain) attrs
      );

      /*nixfmt:disable*/

      # From https://github.com/nix-darwin/nix-darwin/blob/master/modules/system/defaults/dock.nix
      toAppDockTiles = map (item: 
        if (item ? app) then {
            tile-data.file-data._CFURLString = item.app;
            tile-data.file-data._CFURLStringType = 0; 
        } else if (item ? spacer) then {
            tile-data = { };
            tile-type = if item.spacer.small then "small-spacer-tile" else "spacer-tile";
        } else if (item ? folder) then {
            tile-data.file-data._CFURLString = "file://" + item.folder;
            tile-data.file-data._CFURLStringType = 15;
            tile-type = "directory-tile";
        } else if (item ? file) then {
            tile-data.file-data._CFURLString = "file://" + item.file;
            tile-data.file-data._CFURLStringType = 15;
            tile-type = "file-tile";
        } else item );

      toOtherDockTile = let 
          arrangementMap = { name = 1; date-added = 2; date-modified = 3; date-created = 4; kind = 5; };
          displayasMap = { stack = 0; folder = 1; };
          showasMap = { automatic = 0; fan = 1; grid = 2; list = 3; };
          parseFolder = builtins.mapAttrs (name: val:
              if name == "arrangement" then
                arrangementMap.${val}
              else if name == "displayas" then
                displayasMap.${val}
              else if name == "showas" then
                showasMap.${val}
              else
                val );
        in
        map (item: {
          tile-data = {
            file-data._CFURLString = "file://" + (if item ? folder then item.folder.path else item.file);
            file-data._CFURLStringType = 15;
          } // (
            if (item ? folder) then { inherit (parseFolder item.folder) arrangement displayas showas; } else { });
          tile-type = if (item ? folder) then "directory-tile" else "file-tile";
        });

      /*nixfmt:enable*/

      mkAppDockTile = path: { app = path; };
      mkSpacerDockTile = type: { spacer.${type} = true; };
    in
    {
      options = {
        hm.defaults = {
          enable = mkOption {
            type = types.bool;
            default = true;
            description = "Enable per-user configuration of system defaults";
          };
        };
        desktop.dock = {
          enable = mkOption {
            type = types.bool;
            default = false;
            description = "Enable app dock for desktop environnment";
          };
          apps = mkOption {
            type = types.listOf (types.either types.path types.package);
            default = [ ];
            description = "List of apps in the dock";
          };
        };
      };

      config = mkIf cfg.enable {
        targets.darwin.defaults = mapDomain {
          # Global appearance
          NSGlobalDomain = {
            AppleICUForce24HourTime = true;
            _HIHideMenuBar =
              if (config ? desktop.status-bar.enable) then config.desktop.status-bar.enable else null;
          }
          // optionalAttrs theme-enabled (
            {
              AppleInterfaceStyle = if (theme.polarity == "dark") then "Dark" else null;
              AppleIconAppearanceTheme = if (theme.polarity == "dark") then "RegularDark" else null;
              AppleIconAppearanceCustomTintColor = "${theme-lib.RGBStringSep " " (theme-lib.RGBtoFloatRGB (theme-lib.hexToRGB theme.colors.accent))} 0.85";
              AppleIconAppearanceTintColor = "Other";
            }
            // optionalAttrs (theme.darwin.accent >= 9) {
              NSColorSimulateHardwareAccent = true;
              NSColorSimulatedHardwareEnclosureNumber = theme.darwin.accent;
            }
            // optionalAttrs (!(theme.darwin.accent >= 9)) {
              AppleAccentColor = theme.darwin.accent;
            }
          );

          # Gesture
          trackpad = {
            # See https://nix-darwin.github.io/nix-darwin/manual/#opt-system.defaults.trackpad.TrackpadThreeFingerVertSwipeGesture
            TrackpadThreeFingerVertSwipeGesture = 2;
          };

          loginwindow = {
            ClockFontIdentifier = "stencil";
            ClockFontWeight = 860;
          };

          windowmanager = {
            EnableStandardClickToShowDesktop = false;
          };

          dock = {
            mru-spaces = false; # Disable auto-reordering spaces
            showAppExposeGestureEnabled = true;
            showDesktopGestureEnabled = true;
            showLaunchpadGestureEnabled = true;
            showMissionControlGestureEnabled = true;
            showhidden = true;
            autohide = true;
            show-recents = false;
            wvous-br-corner = 4; # Desktop
            wvous-bl-corner = 2; # Mission Control
            wvous-tr-corner = 14; # Quick Note
            wvous-tl-corner = 5; # Screen Saver
          }
          // optionalAttrs config.desktop.dock.enable {
            persistent-apps =
              let
                mkIfPathExists = path: optionalAttrs (builtins.pathExists path) { app = path; };
              in
              toAppDockTiles [
                (mkAppDockTile "/System/Applications/System Settings.app")
                (mkAppDockTile "/System/Applications/App Store.app")
                (mkAppDockTile "/System/Applications/Utilities/Disk Utility.app")
                (mkAppDockTile "${pkgs.ghostty-bin}/Applications/Ghostty.app")
                # (mkAppDockTile (lib.mkIf (xcode-path != null) xcode-path))
                (mkAppDockTile "/System/Applications/TextEdit.app")
                (mkSpacerDockTile "small")
                (mkAppDockTile "/System/Applications/Passwords.app")
                (mkAppDockTile "${pkgs.firefox}/Applications/Firefox.app")
                (mkAppDockTile "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app")
                (mkIfPathExists "/Users/Camille/Applications/YouTube.app")
                (mkAppDockTile "${pkgs.prismlauncher}/Applications/PrismLauncher.app")
                (mkAppDockTile "/System/Applications/Messages.app")
                (mkAppDockTile "/System/Applications/Mail.app")
                (mkAppDockTile "/System/Applications/Calendar.app")
                (mkAppDockTile "/System/Applications/Reminders.app")
                (mkSpacerDockTile "small")
                (mkAppDockTile "/System/Applications/Photos.app")
                (mkAppDockTile "/System/Applications/Music.app")
                (mkAppDockTile "${pkgs.vlc-bin}/Applications/VLC.app")
                # (mkAppDockTile (mkIf config.sys.data-drive.enable "${config.sys.data-drive.path}/Applications/Word.app"))
                # (mkAppDockTile (mkIf config.sys.data-drive.enable "${config.sys.data-drive.path}/Applications/PowerPoint.app"))
                # (mkAppDockTile (mkIf config.sys.data-drive.enable "${config.sys.data-drive.path}/Applications/Excel.app"))
                (mkAppDockTile "/System/Applications/Notes.app")
                (mkAppDockTile "/System/Applications/Preview.app")
              ];
            persistent-others = toOtherDockTile [
              {
                folder = {
                  path = "${config.home.homeDirectory}/";
                  displayas = "folder";
                  showas = "grid";
                  arrangement = "name";
                };
              }
              {
                folder = {
                  path = "${config.home.homeDirectory}/Downloads";
                  displayas = "stack";
                  showas = "fan";
                  arrangement = "date-added";
                };
              }
            ];
          };

          finder = {
            ShowPathbar = true;
            QuitMenuItem = true;
            FXDefaultSearchScope = "SCcf";
            ShowExternalHardDrivesOnDesktop = true;
            ShowHardDrivesOnDesktop = true;
            ShowMountedServersOnDesktop = true;
            ShowRemovableMediaOnDesktop = true;
            NewWindowTarget = "Home";
            FXEnableExtensionChangeWarning = false;
            _FXEnableColumnAutoSizing = true;
          };

          controlcenter = {
            BatteryShowPercentage = false;
            Bluetooth = true;
            FocusModes = true;
            NowPlaying = true;
            Sound = true;
          };
        };

        home.activation.wallpaper = mkIf theme-enabled (
          lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            /usr/bin/osascript -e 'tell application "System Events" to set picture of every desktop to "${theme.wallpaper}"' 
          ''
        );
      };
    };
}
