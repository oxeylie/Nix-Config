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
      nixos.vm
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

  # Set default fs to pass checks for generic configs;
  flake.modules.nixos.default-fs = { lib, ... }: {
    fileSystems."/" = lib.mkDefault {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
    };
    boot.loader.grub.enable = lib.mkDefault false;
  };

  flake.nixosConfigurations =
    attrsForAllMatchingSystems "minimal" (v: lib.hasInfix "linux" v) (
      system:
      nixosSystem {
        inherit system;
        modules = with self.modules.nixos; [
          minimal-config
          default-fs
        ];
      }
    )
    // attrsForAllMatchingSystems "full" (v: lib.hasInfix "linux" v) (
      system:
      nixosSystem {
        inherit system;
        modules = with self.modules.nixos; [
          full-config
          default-fs
        ];
      }
    );
}
