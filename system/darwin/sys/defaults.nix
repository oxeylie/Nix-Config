{ self, ... }:
let
  module-name = "defaults";
  module-class = "darwin";
in
{
  flake.modules.${module-class}.${module-name} =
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
        optionalString
        mkAfter
        mkIf
        ;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [
        self.modules.darwin.sys-conf
        self.modules.generic.theme
      ];

      options.sys = {
        defaults.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Configure system defaults";
        };
      };

      config = mkIf config.sys.defaults.enable {
        # TODO: this should be moved to HM
        system.defaults = {
          # Appearance
          NSGlobalDomain = {
            AppleICUForce24HourTime = true;
            # _HIHideMenuBar = config.home-manager.users.camille.programs.sketchybar.enable;
          }
          // lib.optionalAttrs config.theme.enable {
            AppleIconAppearanceTheme = if (config.theme.polarity == "dark") then "RegularDark" else null;
            AppleInterfaceStyle = if (config.theme.polarity == "dark") then "Dark" else null;
          };

          # Gestures
          trackpad.TrackpadThreeFingerVertSwipeGesture = 2; # See https://nix-darwin.github.io/nix-darwin/manual/#opt-system.defaults.trackpad.TrackpadThreeFingerVertSwipeGesture
          WindowManager.EnableStandardClickToShowDesktop = false;

          # Behaviour
          SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;
          loginwindow.GuestEnabled = false;

          # Apps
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
            # Should take a look into control center
            BatteryShowPercentage = false;
            Bluetooth = true;
            FocusModes = true;
            NowPlaying = true;
            Sound = true;
          };

          dock = {
            mru-spaces = false; # Disable space reordering
            showAppExposeGestureEnabled = true;
            showDesktopGestureEnabled = true;
            showLaunchpadGestureEnabled = true;
            showMissionControlGestureEnabled = true;
            showhidden = true;
            autohide = true;
            show-recents = false;
            wvous-bl-corner = 2; # Mission Control
            wvous-tr-corner = 14; # Quick Note
            wvous-tl-corner = 5; # Screen Saver
            wvous-br-corner = 4; # Desktop
            persistent-apps =
              let
                xcode-path = lib.lists.findFirst (path: builtins.pathExists path) null [
                  "/Applications/Xcode-beta.app"
                  "/Applications/Xcode.app"
                ];
                small-spacer = {
                  spacer.small = true;
                };
                mkIfPathExists = filePath: mkIf (builtins.pathExists filePath) filePath;
              in
              # TODO: do this better
              [
                "/System/Applications/System Settings.app"
                "/System/Applications/App Store.app"
                "/System/Applications/Utilities/Disk Utility.app"
                (lib.mkIf (xcode-path != null) xcode-path)
                "/System/Applications/TextEdit.app"
                small-spacer
                "/System/Applications/Passwords.app"
                "${pkgs.firefox}/Applications/Firefox.app"
                "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app"
                (mkIfPathExists "/Users/camille/Applications/YouTube.app")
                "${pkgs.prismlauncher}/Applications/PrismLauncher.app"
                "/System/Applications/Messages.app"
                "/System/Applications/Mail.app"
                "/System/Applications/Calendar.app"
                "/System/Applications/Reminders.app"
                small-spacer
                "/System/Applications/Photos.app"
                "/System/Applications/Music.app"
                (mkIfPathExists "/Applications/VLC.app")
                (mkIf config.sys.data-drive.enable "${config.sys.data-drive.path}/Applications/Word.app")
                (mkIf config.sys.data-drive.enable "${config.sys.data-drive.path}/Applications/PowerPoint.app")
                (mkIf config.sys.data-drive.enable "${config.sys.data-drive.path}/Applications/Excel.app")
                "/System/Applications/Notes.app"
                (mkIfPathExists "/Applications/PDFgear.app")
              ];
            persistent-others = [
              {
                folder = {
                  path = "${config.users.users.${config.sys.main-user}.home}/";
                  displayas = "folder";
                  showas = "grid";
                  arrangement = "name";
                };
              }
              {
                folder = {
                  path = "${config.users.users.${config.sys.main-user}.home}/Downloads";
                  displayas = "stack";
                  showas = "fan";
                  arrangement = "date-added";
                };
              }
            ];
          };

          # Custom Preferences
          CustomUserPreferences = {
            "com.apple.Safari" = {
              "com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled" = true;
            };

            NSGlobalDomain = mkIf config.theme.enable (
              {
                AppleIconAppearanceCustomTintColor = "${
                  config.lib.theme.RGBStringSep " "
                    # Format color to match float format
                    (config.lib.theme.RGBtoFloatRGB (config.lib.theme.hexToRGB config.theme.colors.accent))
                } 0.85";
                AppleIconAppearanceTintColor = "Other";
              }
              // lib.optionalAttrs (config.theme.darwin.accent >= 9) {
                NSColorSimulateHardwareAccent = true;
                NSColorSimulatedHardwareEnclosureNumber = config.theme.darwin.accent;
              }
              // lib.optionalAttrs (!(config.theme.darwin.accent >= 9)) {
                AppleAccentColor = config.theme.darwin.accent;
              }
            );
          };
        };

        system.activationScripts.defaults.text = mkAfter (
          optionalString config.theme.enable (
            # Reset hardware accent
            optionalString (config.theme.darwin.accent >= 9) ''
              if sudo -u ${config.system.primaryUser} defaults read -g AppleAccentColor &>/dev/null; then
                sudo -u ${config.system.primaryUser} defaults delete -g AppleAccentColor
              fi
            ''
            # Set wallpaper if wallpaper is defined
            + optionalString (config.theme.wallpaper != null) ''
              osascript -e 'tell application "System Events" to set picture of every desktop to "${config.theme.wallpaper}"' 
            ''
          )
        );
      };
    };
}
