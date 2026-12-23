# Since https://github.com/hercules-ci/flake-parts/blob/main/extras/modules.nix lacks the key attr, we re-implement it here
{ lib, moduleLocation, ... }:
let
  inherit (lib)
    mkOption
    types
    mapAttrs
    optionalAttrs
    ;

  # Attribute a key to each module so that it's deduped by the module system
  mkModule =
    name: class: module:
    {
      _file = "${toString moduleLocation}#modules.${class}.${name}";
      key = "${class}-${name}";
      imports = [ module ];
    }
    // optionalAttrs (class != "generic") {
      _class = class;
    };

in
{
  options.flake.modules = mkOption {
    type = types.lazyAttrsOf (types.lazyAttrsOf types.deferredModule);
    default = { };
    # On each submitted module apply the mkModule function to assign a key
    apply = mapAttrs (class: mapAttrs (name: module: mkModule name class module));
  };
}
