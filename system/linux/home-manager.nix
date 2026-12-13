{ self, inputs, ... }: {
  flake.modules.nixos.home-manager = { config, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      self.modules.generic.home-manager
    ];

    config.home-manager = {
      sharedModules = [ ];
      users.${config.sys.main-user or "camille"}.imports = [ ];
    };
  };
}
