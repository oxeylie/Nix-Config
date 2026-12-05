{
  description = "dendritic flake config of @oxeylie";

  outputs =
    args@{ self, ... }:
    let
      tack-inputs = (import ./.tack) {
        overrides = args.tackOverrides or { };
        flakeInputs = args;
      };

      systems = [
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-linux"
      ];

      patched-self = self // {
        inputs = self.inputs // tack-inputs;
      };
      inputs = args // tack-inputs // { self = patched-self; };
      inherit (inputs) flake-parts import-tree;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (import-tree ./modules) ];
      inherit systems;
    };
}
