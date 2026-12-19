{ ... }:
let
  new-attrs = { old, ... }: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/bar_manager.c \
         --replace-fail "bar_manager->window_level = kCGStatusWindowLevel;" \
                        "bar_manager->window_level = kCGPopUpMenuWindowLevel;"
    '';

  };
in
{
  pkgs-overlays = [
    (final: prev: {
      sketchybar = prev.sketchybar.overrideAttrs (old: new-attrs { inherit prev old; });
    })
  ];
}
