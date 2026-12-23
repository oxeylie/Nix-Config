{ ... }:
let
  pkg =
    {
      lib,
      python3Packages,
      fetchFromGitHub,
      hidapi,
      ...
    }:

    python3Packages.buildPythonPackage rec {
      pname = "rpi-keyboard-config";
      version = "1.0";

      src = fetchFromGitHub {
        owner = "raspberrypi";
        repo = "rpi-keyboard-config";
        rev = "v${version}";
        hash = "sha256-/r4Rv3FkWulsYHb/q1ymf+7wNzSQbTDVSOa8QgH/cyk=";
      };

      format = "setuptools";

      propagatedBuildInputs = [
        hidapi
      ];

      doCheck = false;

      postFixup = ''
        wrapProgram $out/bin/rpi-keyboard-config \
          --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ hidapi ]}
      '';

      meta = with lib; {
        description = "RPi Keyboard configuration utility";
        homepage = "https://github.com/raspberrypi/rpi-keyboard-config";
        license = licenses.bsd3;
        maintainers = [ ];
        platforms = platforms.linux;
      };
    };
in
{
  pkgs-overlays = [ (final: prev: { rpi-keyboard-config = prev.callPackage pkg { }; }) ];
}
