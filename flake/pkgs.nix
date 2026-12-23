{
  self,
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkOption types;
  pkgs-config = {
    config.allowUnfree = true;
    overlays = [ self.overlays.default ];
  };
in
{
  options.pkgs-overlays = mkOption {
    type = types.listOf types.raw;
    default = [ ];
    description = "Overlays for pkgs in flake";
  };

  config = {
    flake.overlays.default = lib.composeManyExtensions config.pkgs-overlays;

    perSystem =
      { system, ... }:
      let
        pkgs = import inputs.nixpkgs (pkgs-config // { inherit system; });
      in
      {
        legacyPackages = pkgs;
        _module.args.pkgs = pkgs;
      };

    flake.modules.generic.pkgs = {
      nixpkgs = pkgs-config;
    };
  };
}
