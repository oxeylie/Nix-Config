{ ... }: {
  flake.modules.hm-generic.direnv = { ... }: {
    config.programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };
}
