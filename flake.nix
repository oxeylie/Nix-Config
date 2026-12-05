{
  description = "dendritic flake config of @oxeylie";

  inputs = {
    empty = {
      url = "file:///dev/null";
      flake = false;
    };
  };

  outputs =
    args@{ self, ... }:
    let
      tack-inputs = (import ./.tack) {
        overrides = args.tackOverrides or { };
        flakeInputs = args;
      };

      inputs =
        args
        // tack-inputs
        // {
          self = self // {
            inputs = self.inputs // tack-inputs;
          };
        };
      inherit (tack-inputs) flake-parts import-tree;
    in
    flake-parts.lib.mkFlake { inputs = inputs; } (import-tree ./modules);
}
