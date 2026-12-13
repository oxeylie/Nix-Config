{ self, inputs, ... }: {
  flake.modules.generic.home-manager = { config, ... }: {
    imports = [ self.modules.generic.sys-config ];

    config.home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hmbackup";
      extraSpecialArgs = {
        inherit inputs;
        sys-config = config;
      };
    };
  };
}
