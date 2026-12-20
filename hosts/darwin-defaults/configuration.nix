{ self, inputs, ... }:
let
  inherit (inputs.nixpkgs) lib;
in
{
  flake.modules.darwin.minimal-config = { ... }: {
    imports = with self.modules; [
      generic.pkgs
      generic.theme
      darwin.sys-conf
      darwin.sys-pkgs
      darwin.nix-conf
      darwin.defaults
      darwin.home-manager
    ];

    home-manager.users."camille".imports = with self.modules; [
      hm-generic.home
      hm-generic.ssh
      hm-generic.btop
      hm-generic.fastfetch
      hm-generic.git
      hm-generic.nvim
      hm-generic.ghostty
      hm-generic.zsh
      hm-generic.theme
      hm-darwin.home
    ];
  };

  flake.modules.darwin.full-config = { ... }: {
    imports = with self.modules; [
      generic.data-drive
      darwin.minimal-config # We base ourselves from minimal module
      darwin.wm
      darwin.homebrew
    ];

    home-manager.users."camille".imports = with self.modules; [
      hm-generic.prismlauncher
      hm-generic.alacritty
      hm-generic.firefox
      hm-generic.direnv
      hm-generic.shell-env
      hm-generic.data-link
      hm-darwin.desktop
      hm-darwin.dotfiles
    ];
  };

  flake.darwinConfigurations.default = { };
}
