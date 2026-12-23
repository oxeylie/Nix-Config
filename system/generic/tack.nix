{ inputs, ... }: {
  flake.modules.generic.tack = { pkgs, ... }: {
    environment.systemPackages = [ inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack ];
  };
}
