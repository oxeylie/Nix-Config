{ ... }:
let
  new-package =
    { pkgs, ... }:
    let
      inherit (pkgs) lib;
    in
    if pkgs.stdenv.hostPlatform.isDarwin then
      pkgs.stdenvNoCC.mkDerivation rec {
        name = "palera1n";
        version = "2.3";
        src = pkgs.fetchurl {
          url = "https://github.com/palera1n/palera1n/releases/download/v${version}/palera1n-macos-arm64";
          hash = "sha256-8hSkaXjO07ZqslVf9RaB8hvxP9l9W2kqpCCkumpx0mM=";
        };
        dontUnpack = true;
        installPhase = ''
          runHook preInstall
          install -Dm755 $src $out/bin/palera1n
          runHook postInstall
        '';
        meta.platforms = lib.platforms.darwin;
      }
    else
      pkgs.palera1n;
in
{
  pkgs-overlays = [
    (final: prev: { palera1n = new-package { pkgs = prev; }; })
  ];
}
