{ ... }: {
  flake.modules.hm-generic.btop =
    { lib, ... }:
    let
      inherit (lib) mkDefault;
    in
    {
      programs.btop = {
        enable = true;
        settings = {
          color_theme = mkDefault "Default";
          theme_background = false;
          proc_tree = true;
        };
      };
    };
}
