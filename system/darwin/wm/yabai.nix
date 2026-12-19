{ ... }: {
  flake.modules.darwin.yabai =
    { lib, config, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.wm;
    in
    {
      options.wm.yabai = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable features for yabai at system-level";
        };
      };

      config = {
        services.yabai.enableScriptingAdditions = cfg.yabai.enable;
      };
    };
}
