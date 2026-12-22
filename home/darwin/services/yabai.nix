{ ... }:
let
  module-name = "yabai";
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
        mkOption
        types
        mapAttrsToList
        concatStringsSep
        mkIf
        optionalString
        optionals
        ;
      cfg = config.services.yabai;

      hasConfig = cfg.config != { } || cfg.extraConfig != "";
      toYabaiConfig =
        opts: concatStringsSep "\n" (mapAttrsToList (p: v: "yabai -m config ${p} ${toString v}") opts);
      configFile = pkgs.writeScript "yabairc" (
        optionalString (cfg.config != { }) ((toYabaiConfig cfg.config) + "\n")
        + optionalString (cfg.extraConfig != "") (cfg.extraConfig + "\n")
      );
    in
    {
      key = "${module-class}-${module-name}";

      options.services.yabai = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to enable the yabai window manager.";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.yabai;
          description = "The yabai package to use.";
        };
        config = mkOption {
          type = types.attrs;
          default = { };
          description = "Key/Value pairs to pass to yabai's 'config' domain, via the configuration file.";
        };
        extraConfig = mkOption {
          type = types.lines;
          default = "";
          description = "Extra arbitrary configuration to append to the configuration file";
        };
      };

      config = mkIf cfg.enable {
        home.packages = [ pkgs.yabai ];

        launchd.agents.yabai = {
          inherit (cfg) enable;

          config = {
            ProgramArguments = [
              "${lib.getExe cfg.package}"
            ]
            ++ optionals hasConfig [
              "-c"
              "${configFile}"
            ];
            KeepAlive = true;
            RunAtLoad = true;
            EnvironmentVariables.PATH = "${cfg.package}/bin:${osConfig.environment.systemPath}";
          };
        };
      };
    };
}
