{ ... }: {
  flake.modules.darwin.wacom-driver =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkOption types mkIf;
      cfg = config.services.wacom-driver;
      link-script =
        abs_path:
        if cfg.enable then
          ''[ -e "${abs_path}" ] || ln -s "${cfg.package}/${abs_path}" "${abs_path}"''
        else
          ''[ -e "${abs_path}" ] && rm -rf "${abs_path}"'';

    in
    {
      options.services.wacom-driver = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable wacom tbalet driver service";
        };
        auto-run = mkOption {
          type = types.bool;
          default = false;
          description = "Launch automatically driver";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.wacom-tablet-driver;
          description = "Driver package";
        };
      };

      config = {
        system.activationScripts.postActivation.text = lib.mkAfter (
          lib.concatStringsSep "\n" [
            (link-script "/Library/Frameworks/WacomMultiTouch.framework")
            (link-script "/Library/Internet Plug-Ins/WacomTabletPlugin.plugin")
            (link-script "/Library/PreferencePanes/PenTablet.prefpane")
            (link-script "/Library/PrivilegedHelperTools/com.wacom.TabletHelper.app")
          ]
        );

        environment.systemPackages = mkIf cfg.enable [
          cfg.package
        ];

        launchd.agents."wacom-pentablet-driver" = mkIf cfg.enable {
          command = "'${cfg.package}/Library/Application Support/Tablet/PenTabletDriver.app/Contents/MacOS/PenTabletDriver'";
          environment = {
            "RUN_WITH_LAUNCHD" = "1";
          };
          serviceConfig = {
            Label = "com.wacom.pentablet";
            LimitLoadToSessionType = [
              "Aqua"
              "LoginWindow"
            ];
            RunAtLoad = cfg.auto-run;
            KeepAlive = cfg.auto-run;
            ThrottleInterval = 2;
          };
        };

      };
    };
}
