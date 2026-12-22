{ ... }:
let
  new-attrs = { pkgs, old, ... }: {
    src = pkgs.fetchFromGitHub {
      owner = "AhsanFazal";
      repo = "yabai";
      rev = "ad8d5adfdc39c76399599ae79a264f2525f6ca5e"; # Or pin to a specific commit
      hash = "sha256-berfA3vYih1YuCCSBEvpocCn2EPj+ZpftPmsE65ILWo="; # Replace with actual hash
    };
    dontBuild = false;
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.apple-sdk_15 ];
    postPatch = ''
      substituteInPlace makefile \
        --replace-fail "-arch x86_64" ""
    '';
  };
in
{
  pkgs-overlays = [
    (final: prev: {
      yabai = prev.yabai.overrideAttrs (
        old:
        new-attrs {
          inherit old;
          pkgs = prev;
        }
      );
    })
  ];
}
