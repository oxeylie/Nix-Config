{ ... }:
let
  module-name = "yabai";
  module-class = "darwin";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, config, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.wm;
    in
    {
      key = "${module-class}-${module-name}";

      options.wm.yabai = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable features for yabai at system-level";
        };
      };

      config = {
        services.yabai.enableScriptingAddition = cfg.yabai.enable;
      };
    };
}
