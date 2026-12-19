{ config, ... }:
let
  flake-resources = config.lib.resources;
in
{
  flake.modules.hm-darwin.dotfiles =
    { lib, ... }:
    {
      home.file = {
        "Library/Services/Force Unmount.workflow".source = "${flake-resources.resources}/force-unmount.workflow";
        "Library/Services/Make Symlink.workflow".source = "${flake-resources.resources}/make-symLink.workflow";
      };

      home.activation.externalDriveLinks = lib.hm.dag.entryAfter [
        "writeBoundary"
      ] ''ln -sfn "$HOME/.clang-format" "$HOME/Projects/.clang-format"'';
    };
}
