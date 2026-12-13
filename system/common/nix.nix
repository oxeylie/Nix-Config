{ self, ... }: {
  flake.modules.generic.nix-conf = { config, ... }: {
    imports = [
      self.modules.generic.sys-conf
    ];

    config = {
      nix = {
        enable = true;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          trusted-users = [
            config.sys.main-user
            "root"
          ];
        };
        gc.options = "--delete-older-than 15d";
      };

      system.configurationRevision = self.rev or self.dirtyRev or null;
    };
  };
}
