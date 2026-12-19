{ ... }: {
  flake.modules.hm-generic.direnv = { ... }: {
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };
}
