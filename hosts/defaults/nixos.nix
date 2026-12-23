{
  self,
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (inputs.nixpkgs.lib) nixosSystem;
  inherit (config.lib.configurations) attrsForAllMatchingSystems;
in
{
  flake.modules.nixos.minimal-config = {
    imports = with self.modules; [
      generic.minimal-config # Inherit from base configs

      nixos.console
    ];

    home-manager.users."camille".imports = with self.modules.homeManager; [
      nixos-home
    ];
  };

  flake.modules.nixos.full-config = {
    imports = with self.modules; [
      generic.full-config # Inherit from base configs
      nixos.minimal-config
    ];
  };

  flake.nixosConfigurations =
    attrsForAllMatchingSystems "minimal" (v: lib.hasInfix "linux" v) (
      system:
      nixosSystem {
        inherit system;
        modules = [ self.modules.nixos.minimal-config ];
      }
    )
    // attrsForAllMatchingSystems "full" (v: lib.hasInfix "linux" v) (
      system:
      nixosSystem {
        inherit system;
        modules = [ self.modules.nixos.full-config ];
      }
    );
}
