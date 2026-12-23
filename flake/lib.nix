{ lib, config, ... }:
let
  inherit (lib)
    mkOption
    types
    listToAttrs
    nameValuePair
    hasAttrByPath
    getAttrFromPath
    ;
in
{
  options.lib = mkOption {
    default = { };
    type = types.attrsOf types.attrs;
    description = "This option allows modules to define helper functions, constants, etc.";
  };

  config.lib = {
    # Make attrs for all systems respecting a given filter
    configurations.attrsForAllMatchingSystems =
      name: filter: func:
      listToAttrs (
        map (system: nameValuePair "${name}-${system}" (func system)) (
          builtins.filter filter config.systems
        )
      );

    # Transform a option path string into a path list
    options.strToOpt = path: lib.splitString "." path;

    # Returns true if the options is defined and respects the condition in the given function else false
    options.isDefAndRespects =
      path: set: pred:
      hasAttrByPath path set && pred (getAttrFromPath path set);
  };
}
