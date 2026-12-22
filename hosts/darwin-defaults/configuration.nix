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
  flake.modules.darwin.minimal-config = { ... }: {
    imports = with self.modules; [
      generic.pkgs
      generic.theme
      generic.gruvbox-theme
      darwin.secrets
      darwin.sys-conf
      darwin.sys-pkgs
      darwin.nix-conf
      darwin.defaults
      darwin.home-manager
    ];

    home-manager.users."camille".imports = with self.modules; [
      homeManager.generic-home
      homeManager.darwin-home
      homeManager.ssh
      homeManager.btop
      homeManager.fastfetch
      homeManager.git
      homeManager.nvim
      homeManager.ghostty
      homeManager.zsh
      homeManager.theme
    ];
  };

  flake.modules.darwin.full-config = { ... }: {
    imports = with self.modules; [
      darwin.minimal-config # We base ourselves from minimal module

      generic.data-drive
      darwin.wm
      darwin.homebrew
      darwin.wacom-driver
    ];

    home-manager.users."camille".imports = with self.modules; [
      homeManager.darwin-dotfiles
      homeManager.prismlauncher
      homeManager.alacritty
      homeManager.firefox
      homeManager.direnv
      homeManager.shell-env
      homeManager.data-link
      homeManager.sketchybar
      homeManager.desktop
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
