{ inputs, ... }: {
  overlays = [
    (final: prev: { inherit (inputs.tack.packages.${prev.stdenv.hostPlatform.system}) tack; })
  ];
}
