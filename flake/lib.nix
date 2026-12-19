{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options = {
    lib = mkOption {
      default = { };
      type = types.attrsOf lib.types.attrs;
      description = ''
        This option allows modules to define helper functions, constants, etc.
      '';
    };
  };
}
