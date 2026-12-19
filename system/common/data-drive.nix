{ ... }: {
  flake.modules.generic.data-drive =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options = {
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
