{ ... }:
let
  module-name = "data-drive";
  module-class = "generic";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      key = "${module-class}-${module-name}";

      options.sys = {
        data-drive = {
          enable = mkOption {
            type = types.bool;
            default = false;
            description = "Enable linking of data-drive";
          };
          path = mkOption {
            type = types.str;
            default = "";
            description = "Mount point for the shared disk";
          };
        };
      };
    };
}
