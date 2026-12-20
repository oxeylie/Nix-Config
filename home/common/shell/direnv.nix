{ ... }:
let
  module-name = "direnv";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} = { ... }: {
    key = "${module-class}-${module-name}";

    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };
}
