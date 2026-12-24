{ inputs, ... }: {
  imports = with inputs.flake-modules.flakeModules; [
    checks
    darwin
    lib
    modules
    pkgs
    vms
  ];
}
