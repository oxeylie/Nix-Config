{ lib, config, ... }:
let
  inherit (lib)
    mkOption
    types
    listToAttrs
    nameValuePair
    ;
in
{
  options = {
    lib = mkOption {
      default = { };
      type = types.attrsOf types.attrs;
      description = "This option allows modules to define helper functions, constants, etc.";
    };
    flake.darwinConfigurations = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.raw;
      default = { };
    };
  };

  config = {
    lib.configurations = {
      attrsForAllMatchingSystems =
        name: filter: func:
        listToAttrs (
          map (system: nameValuePair "${name}-${system}" (func system)) (
            builtins.filter filter config.systems
          )
        );
    };
  };
}
