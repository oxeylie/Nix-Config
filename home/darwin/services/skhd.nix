{ ... }:
let
  module-name = "skhd";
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
        optionals
        ;
      cfg = config.services.skhd;
      hasConfig = cfg.skhdConfig != "";

      configFile = pkgs.writeText "skhdrc" cfg.config;
    in
    {
      key = "${module-class}-${module-name}";

      options = {
        services.skhd = {
          enable = mkOption {
            type = types.bool;
            default = false;
            description = "Enable skhd";
          };
          package = mkOption {
            type = types.package;
            default = pkgs.skhd;
            description = "skhd package";
          };
          config = mkOption {
            type = types.lines;
            default = "skhdrc config";
          };
        };
      };

      config = mkIf cfg.enable {
        launchd.agents.yabai = {
          inherit (cfg) enable;

          config = {
            ProgramArguments = [
              (lib.getExe cfg.package)
            ]
            ++ optionals hasConfig [
              "-c"
              configFile
            ];
            KeepAlive = true;
            RunAtLoad = true;
            EnvironmentVariables.PATH = "${cfg.package}/bin:${osConfig.environment.systemPath}";
          };
        };
      };
    };
}
