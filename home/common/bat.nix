{ ... }: {
  flake.modules.hm-generic.bat = { ... }: {
    config = {
      programs.bat = {
        enable = true;
        config = {
          theme = "ansi";
        };
      };
      # stylix.targets.bat.enable = false;
    };
  };
}
