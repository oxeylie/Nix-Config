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
  options.flake.darwinConfigurations = mkOption {
    type = types.lazyAttrsOf types.raw;
    default = { };
  };

  config.lib.configurations = {
    # Make attrs for all systems respecting a given filter
    attrsForAllMatchingSystems =
      name: filter: func:
      listToAttrs (
        map (system: nameValuePair "${name}-${system}" (func system)) (
          builtins.filter filter config.systems
        )
      );
  };
}
