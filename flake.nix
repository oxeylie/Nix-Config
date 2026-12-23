{
  description = "dendritic flake config of @oxeylie";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://nixos-raspberrypi.cachix.org"
      "https://cache.manic.systems"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
    ];
  };

  outputs =
    args@{ self, ... }:
    let
      systems = [
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-linux"
      ];

      tack-inputs = (import ./.tack) {
        overrides = args.tackOverrides or { };
        flakeInputs = args;
      };
      patched-self = self // {
        inputs = self.inputs // tack-inputs;
      };
      inputs = args // tack-inputs // { self = patched-self; };

      inherit (inputs) flake-parts import-tree nixpkgs;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      inherit systems;
      imports = [
        (import-tree
          # Filters for imports
          (i: i.filterNot (nixpkgs.lib.hasPrefix "/."))
          (i: i.filterNot (nixpkgs.lib.hasInfix "flake.nix"))
          ./.
        )
      ];
    };
}
