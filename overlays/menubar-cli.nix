{ config, ... }:
let
  pkg =
    { pkgs, lib, ... }:
    pkgs.stdenv.mkDerivation {
      name = "menubar-cli";
      version = "2.2";

      src = "${config.lib.resources.src}/menubar-cli";

      nativeBuildInputs = [ pkgs.clang ];

      buildPhase = ''
        make
      '';

      installPhase = ''
        mkdir -p $out/bin
        cp bin/menubar $out/bin/
      '';

      meta.platforms = lib.platforms.darwin;
    };
in
{
  pkgs-overlays = [ (final: prev: { menubar-cli = prev.callPackage pkg { }; }) ];
}
