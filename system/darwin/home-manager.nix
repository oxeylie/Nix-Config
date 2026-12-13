{ self, inputs, ... }: {
  flake.modules.darwin.home-manager = { config, ... }: {
    imports = [
      inputs.home-manager.darwinModules.home-manager
      self.modules.generic.home-manager
    ];

    config.home-manager = {
      sharedModules = [ ];
      users.${config.sys.main-user or "camille"}.imports = [ ];
    };
  };
}
