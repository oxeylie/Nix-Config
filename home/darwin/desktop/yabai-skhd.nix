{ self, config, ... }:
let
  inherit (config.lib.options) isDefAndRespects strToOpt;
in
{
  flake.modules.homeManager.yabai-skhd =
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
        concatStringsSep
        optionalString
        ;
      cfg = config.desktop.yabai-skhd;
      theme-enabled = isDefAndRespects (strToOpt "theme.enable") config (v: v);
      theme = config.theme;
      theme-lib = config.lib.theme;

      ignoredApps = [
        "System Settings"
        "LuLu"
        "Stickies"
      ];

      startup-disk = pkgs.writeShellScriptBin "startup-disk" ''
        open x-apple.systempreferences:com.apple.Startup-Disk-Settings.extension
      '';
      shutdown = pkgs.writeShellScriptBin "shutdown" ''
        osascript -e 'tell app "loginwindow" to «event aevtrsdn»'
      '';
      restart = pkgs.writeShellScriptBin "restart" ''
        osascript -e 'tell app "loginwindow" to «event aevtrrst»'
      '';
      screensaver = "/System/Library/CoreServices/ScreenSaverEngine.app/Contents/MacOS/ScreenSaverEngine";
      quit-all-apps = pkgs.writeShellScriptBin "quit-all-apps" ''
        apps=$(osascript -e 'tell application "System Events" to get name of every application process whose background only is false' | sed 's/, /,/g')

        IFS=',' read -r -a app_list <<< "$apps"

        for app in "''${app_list[@]}"; do
            if [[ "$app" != "Finder" ]]; then
                echo "Quitted $app"
                killall "$app"
            fi
        done
      '';
    in
    {
      options.desktop.yabai-skhd.enable = mkOption {
        type = types.bool;
        default = false;
      };

      imports = [ self.modules.homeManager.yabai ];

      config = mkIf cfg.enable {
        services.yabai = {
          enable = true;
          config =
            let
              inherit (config.desktop) padding;
            in
            {
              layout = "bsp";
              focus_follows_mouse = "off";
              mouse_follows_focus = "on";
              window_placement = "second_child";

              window_opacity = "on";
              active_window_opacity = 1.0;
              normal_window_opacity = 0.97;
              window_opacity_duration = 0.15;
              window_animation_duration = 0.22;

              menubar_opacity = 0.0;
              external_bar = "all:${toString padding.bar-top}:${toString padding.bar-bottom}";

              top_padding = padding.top;
              bottom_padding = padding.bottom;
              left_padding = padding.left;
              right_padding = padding.right;
              window_gap = padding.windows;
            }
            // optionalAttrs theme-enabled {
              insert_feedback_color = "0xff${theme-lib.hexColorToHexValue theme.colors.colors.blue}";
            };

          extraConfig = concatStringsSep "\n" (
            (map (name: "yabai -m rule --add app=\"^${name}$\" manage=off") ignoredApps)
            ++ [
              ''
                yabai -m signal --add event=dock_did_restart action="sudo yabai --load-sa"
                sudo yabai --load-sa
              ''
            ]
          );
        };

        services.skhd = {
          inherit (cfg) enable;
          config =
            let
              yabai = lib.getExe config.services.yabai.package;
              super = "ralt";
              mod = "cmd";
              shift = "shift";
              ctrl = "ctrl";
            in
            ''
              # Spaces
              ${super} + ${ctrl} - up : sh -c '${yabai} -m space --create; ${yabai} -m space --focus "$(${yabai} -m query --spaces | jq "[.[] | select(.display == ($(${yabai} -m query --displays --display | jq .index))) ] | max_by(.index).index")"'
              ${super} + ${ctrl} - down : ${yabai} -m space --destroy
              ${super} + ${ctrl} - right : ${yabai} -m space --move next
              ${super} + ${ctrl} - left : ${yabai} -m space --move prev

              # Window
              ${super} - up : ${yabai} -m window --focus north
              ${super} - down : ${yabai} -m window --focus south
              ${super} - right : ${yabai} -m window --focus east
              ${super} - left : ${yabai} -m window --focus west
              # Swap
              ${super} + ${mod} - up : ${yabai} -m window --swap north
              ${super} + ${mod} - down : ${yabai} -m window --swap south
              ${super} + ${mod} - right : ${yabai} -m window --swap east
              ${super} + ${mod} - left : ${yabai} -m window --swap west
              # Warp
              ${super} + ${shift} - up : ${yabai} -m window --warp north
              ${super} + ${shift} - down : ${yabai} -m window --warp south
              ${super} + ${shift} - right : ${yabai} -m window --warp east
              ${super} + ${shift} - left : ${yabai} -m window --warp west
              # Toggles
              ${super} - return : ${yabai} -m window --toggle float
              ${super} + ${shift} - return : ${yabai} -m window --toggle sticky
              # Move to Spaces
              ${ctrl} + ${shift} - right : sh -c '${yabai} -m window --space next; ${yabai} -m space --focus next'
              ${ctrl} + ${shift} - left : sh -c '${yabai} -m window --space prev; ${yabai} -m space --focus prev'
              ${ctrl} + ${shift} + ${mod} - right : sh -c '${yabai} -m window --display east; ${yabai} -m display --focus east'
              ${ctrl} + ${shift} + ${mod} - left : sh -c '${yabai} -m window --display west; ${yabai} -m display --focus west'

              # Layout Management
              ${super} + ${mod} - k : ${yabai} -m space --rotate 270
              ${super} + ${mod} - j : ${yabai} -m space --rotate 90
              ${mod} + ${ctrl} + alt - m : ${yabai} -m space --layout bsp
              ${mod} + ${ctrl} + alt - f : ${yabai} -m space --layout float

              # Utilities
              ${optionalString config.programs.ghostty.enable "${ctrl} + ${mod} + alt - t : open ${config.programs.ghostty.package}/Applications/Ghostty.app"}
              ${ctrl} + ${mod} + alt - q : ${lib.getExe quit-all-apps}
              ${ctrl} + ${mod} + alt - s : ${lib.getExe startup-disk}
              ${shift} + ${ctrl} + alt - q : ${screensaver}
              ${ctrl} + alt - escape : ${lib.getExe shutdown}
              ${mod} + ${ctrl} - escape : ${lib.getExe restart}
              ${super} + ${mod} - space : sketchybar --trigger menu_toggle
            '';
        };
      };
    };
}
