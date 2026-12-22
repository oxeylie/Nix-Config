{ ... }:
let
  module-name = "shell-env";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      ...
    }:
    let
      inherit (lib) optionalAttrs mkOption types;
    in
    {
      key = "${module-class}-${module-name}";

      options.hm = {
        shell.extraInitContent = mkOption {
          type = types.lines;
          default = "";
          description = "Extra init content added to shell rc";
        };
      };

      config = {
        home.sessionVariables = optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          XDG_CONFIG_HOME = "$HOME/.config";
          MANPATH = "/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/share/man:$MANPATH";
        };

        hm.shell.extraInitContent = ''
          alias ll="${lib.getExe pkgs.eza} --long --header --git --icons=auto"
          alias fzf-p="${lib.getExe pkgs.fzf} --preview='bat --color=always --style=numbers {}' --bind 'focus:transform-header:file --brief {}'"
        '';

        home.packages = with pkgs; [
          eza
          fzf
        ];

        programs.fzf = {
          enable = true;
          enableZshIntegration = true;
          defaultOptions = [
            "--style full"
            "--height 80%"
            "--layout reverse"
            "--border top"
            "--color fg:8,fg+:2,header:5,hl:13,hl+:5,info:6,marker:2,pointer:10,prompt:6,spinner:2"
          ];
        };

        programs.bat = {
          enable = true;
          config.theme = "ansi";
        };
        # stylix.targets.bat.enable = false;
      };
    };
}
