{
  flake.modules.homeManager.applications =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib.hm.dag) entryAfter;
    in
    {
      targets.darwin.copyApps.enable = false;
      targets.darwin.linkApps.enable = false;

      home.activation.appAliases = entryAfter [ "writeBoundary" ] (
        let
          apps = pkgs.buildEnv {
            name = "hm-applications";
            paths = config.home.packages;
            pathsToLink = [ "/Applications" ];
          };
          state = "${config.home.homeDirectory}/Applications/.nix-aliases";
        in
        ''
          run mkdir -p "$(dirname "${state}")"

          [ -f "${state}" ] && while read -r f; do run rm -f "$f"; done < "${state}"
          : > "${state}"

          find "${apps}/Applications" -maxdepth 1 -type l -exec readlink '{}' + |
          while read -r src; do
            target="${config.home.homeDirectory}/Applications/$(basename "$src")"
            if [ -e "$target" ]; then echo "skip $target (exists)" >&2; continue; fi
            run ${lib.getExe pkgs.mkalias} "$src" "$target"
            echo "$target" >> "${state}"
          done
        ''
      );
    };
}
