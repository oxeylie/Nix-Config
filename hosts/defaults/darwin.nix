{
  self,
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (inputs.nix-darwin.lib) darwinSystem;
  inherit (config.lib.configurations) attrsForAllMatchingSystems;
in
{
  flake.modules.darwin.minimal-config = {
    imports = with self.modules; [
      generic.minimal-config # Inherit from base configs

      darwin.defaults
			darwin.applications
    ];

    home-manager.users."camille".imports = with self.modules.homeManager; [
      darwin-home
      defaults
			applications
    ];
  };

  flake.modules.darwin.full-config = {
    imports = with self.modules; [
      generic.full-config # Inherit from base configs
      darwin.minimal-config

      darwin.homebrew
      darwin.wacom-driver
      darwin.linux-builder
    ];

    home-manager.users."camille".imports = with self.modules.homeManager; [
      darwin-dotfiles
      sketchybar
    ];
  };

  flake.darwinConfigurations =
    attrsForAllMatchingSystems "minimal" (v: lib.hasInfix "darwin" v) (
      system:
      darwinSystem {
        inherit system;
        modules = [ self.modules.darwin.minimal-config ];
      }
    )
    // attrsForAllMatchingSystems "full" (v: lib.hasInfix "darwin" v) (
      system:
      darwinSystem {
        inherit system;
        modules = [ self.modules.darwin.full-config ];
      }
    );
}
