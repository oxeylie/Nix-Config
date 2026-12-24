{ self, lib, ... }: {
  perSystem = { pkgs, system, ... }:
    let
      hosts = lib.filterAttrs
        (_: c: c.pkgs.stdenv.hostPlatform.system == system)
        (self.nixosConfigurations // self.darwinConfigurations);
    in {
      checks = lib.mapAttrs' (name: c:
        lib.nameValuePair "eval-${name}" (pkgs.runCommand "eval-${name}" {
          drv = builtins.unsafeDiscardOutputDependency c.config.system.build.toplevel.drvPath;
        } "touch $out")) hosts;
    };
}
