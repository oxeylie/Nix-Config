{
  description = "dendritic flake config of @oxeylie";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://nixos-raspberrypi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
    ];
  };

  outputs =
    args@{ self, ... }:
    let
      # Fetch inputs from tack
      tack-inputs = (import ./.tack) {
        overrides = args.tackOverrides or { };
        flakeInputs = args;
      };
      # Create ouputs for all those systems
      systems = [
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-linux"
      ];
      patched-self = self // {
        inputs = self.inputs // tack-inputs;
      };
      inputs = args // tack-inputs // { self = patched-self; };
      # Expose inputs
      inherit (inputs) flake-parts import-tree nixpkgs;
    in
    # Make a flake from imported modules
    flake-parts.lib.mkFlake { inherit inputs; } {
      # Import moldules from modules directory
      imports = [
        (import-tree
          # filters
          (i: i.filterNot (nixpkgs.lib.hasPrefix "/."))
          (i: i.filterNot (nixpkgs.lib.hasInfix "flake.nix"))
          ./.
        )
        flake-parts.flakeModules.modules
      ];
      inherit systems;
    };
}
