{ ... }: {
  flake.modules.hm-darwin.dotfiles =
    { lib, ... }:
    {
      home.file = {
        "Library/Group Containers/UBF8T346G9.Office/User Content.localized/Themes.localized/Default Theme.potm".source =
          ../../resources/Excel_Default.potm;
        "Library/Services/Force Unmount.workflow".source = ../../resources/Force-Unmount.workflow;
        "Library/Services/Make Symlink.workflow".source = ../../resources/Make-SymLink.workflow;
      };

      home.activation.externalDriveLinks = lib.hm.dag.entryAfter [
        "writeBoundary"
      ] ''ln -sfn "$HOME/.clang-format" "$HOME/Projects/.clang-format"'';
    };
}
