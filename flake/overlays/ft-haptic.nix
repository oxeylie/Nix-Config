{ config, ... }:
let
  pkg =
    { pkgs, lib, ... }:
    pkgs.stdenv.mkDerivation {
      name = "ft-haptic";
      version = "1.0";

      src = "${config.lib.resources.src}/ft-haptic";

      nativeBuildInputs = [ pkgs.clang ];

      buildPhase = ''
        make
      '';

      installPhase = ''
        mkdir -p $out/bin
        cp bin/ft-haptic $out/bin/
      '';

      meta.platforms = lib.platforms.darwin;
    };
in
{
  pkgs-overlays = [ (final: prev: { ft-haptic = prev.callPackage pkg { }; }) ];
}
