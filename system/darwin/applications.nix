{
  flake.modules.darwin.applications =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) mkForce optionalString;
      cfg = config.sys;
    in
    {
      system.activationScripts.applications.text =
        let
          apps = pkgs.buildEnv {
            name = "system-applications";
            paths = config.environment.systemPackages;
            pathsToLink = [ "/Applications" ];
          };
          state = "/Applications/.nix-aliases";
        in
        mkForce (
          ''
            mkdir -p "$(dirname "${state}")"

            [ -f "${state}" ] && while read -r f; 
              do rm -f "$f";
            done < "${state}"
            : > "${state}"

            find "${apps}/Applications" -maxdepth 1 -type l -exec readlink '{}' + |
            while read -r src; do
              target="/Applications/$(basename "$src")"
              if [ -e "$target" ]; then echo "skip $target (exists)" >&2; continue; fi
              ${lib.getExe pkgs.mkalias} "$src" "$target"
              echo "$target" >> "${state}"
            done

          ''
          + optionalString ((cfg ? data-drive.enable) && cfg.data-drive.enable) ''
            apps="${cfg.data-drive.path}/Applications"
            [ -d "$apps" ] && find "$apps" -maxdepth 1 -name '*.app' -type d -print |
            while read -r src; do
              target="/Applications/$(basename "$src")"
              if [ -e "$target" ]; then echo "skip $target (exists)" >&2; continue; fi
              ${lib.getExe pkgs.mkalias} "$src" "$target"
              echo "$target" >> "${state}"
            done
          ''
        );
    };
}
