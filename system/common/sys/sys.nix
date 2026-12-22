{ ... }:
let
  module-name = "sys-conf";
  module-class = "generic";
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
      inherit (lib) mkOption types;
      cfg = config.sys;
      capitalize = str: lib.toUpper (builtins.substring 0 1 str) + (builtins.substring 1 (-1) str);
    in
    {
      key = "${module-class}-${module-name}";

      options.sys = {
        main-user = mkOption {
          type = types.str;
          default = "camille";
          description = "Main user name";
        };
      };

      config = {
        services.openssh = {
          enable = true;
        };

        programs.zsh.enable = true;

        users.users.${cfg.main-user} = {
          uid = 501;
          home =
            if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${cfg.main-user}" else "/home/${cfg.main-user}";
          name = cfg.main-user;
          shell = pkgs.zsh;
          description = capitalize cfg.main-user;
        };

        system.stateVersion = 7;
      };
    };
}
