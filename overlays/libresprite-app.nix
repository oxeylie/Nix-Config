{ ... }:
let
  new-attrs =
    { prev, ... }:
    let
      inherit (prev) lib;
    in
    {
      postInstall = lib.optionalString prev.stdenv.hostPlatform.isDarwin ''
        # Skip the thumbnailer substitution that fails on macOS
        echo "Skipping thumbnailer substitution on Darwin"
      '';
    };
  pkg =
    { pkgs, lib, ... }:
    pkgs.stdenv.mkDerivation {

      name = "libresprite-app";
      version = pkgs.libresprite.version;

      src = pkgs.emptyDirectory;
      nativeBuildInputs = [ ]; # or gcc if needed

      buildPhase =
        let
          wrapper = pkgs.libresprite.name + "-wrapper";
        in
        ''
          app_path=Applications/LibreSprite.app
          plutil=/usr/bin/plutil
          sips=/usr/bin/sips

          mkdir -p $app_path/Contents/MacOS
          mkdir -p $app_path/Contents/Resources

          ln -s ${pkgs.writeShellScriptBin "${wrapper}" ''
            ${pkgs.libresprite}/bin/libresprite
          ''}/bin/${wrapper} $app_path/Contents/MacOS/
          $sips -s format icns ${pkgs.libresprite}/share/libresprite/data/icons/ase64.png -z 128 128 \
            --out $app_path/Contents/Resources/AppIcon.icns

          $plutil -create xml1 $app_path/Contents/Info.plist
          $plutil -insert CFBundleName -string "${pkgs.libresprite.name}" $app_path/Contents/Info.plist
          $plutil -insert CFBundleDisplayName -string "${pkgs.libresprite.name}" $app_path/Contents/Info.plist
          $plutil -insert CFBundleIdentifier -string "org.nixos.${pkgs.libresprite.name}" $app_path/Contents/Info.plist
          $plutil -insert CFBundleVersion -string "${pkgs.libresprite.version}" $app_path/Contents/Info.plist
          $plutil -insert CFBundleExecutable -string "${wrapper}" $app_path/Contents/Info.plist
          $plutil -insert CFBundleIconFile -string "AppIcon" $app_path/Contents/Info.plist
          $plutil -insert CFBundlePackageType -string "APPL" $app_path/Contents/Info.plist
          $plutil -insert NSPrincipalClass -string "NSApplication" $app_path/Contents/Info.plist
        '';

      installPhase = ''
        mkdir -p $out/Applications
        cp -r Applications/ $out/
      '';

      meta.platforms = lib.platforms.darwin;
    };
in
{
  pkgs-overlays = [
    (final: prev: {
      libresprite = prev.libresprite.overrideAttrs (old: new-attrs { inherit prev old; });
      libresprite-app = final.callPackage pkg { };
    })
  ];
}
