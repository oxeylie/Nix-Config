{
  flake.modules.darwin.linux-builder =
    { pkgs, lib, ... }:
    let
      inherit (lib) mkForce;
    in
    {
      nix.linux-builder = {
        enable = true;
        package = pkgs.darwin.linux-builder-vz;
        systems = [
          "aarch64-linux"
          "x86_64-linux"
        ];
        config = {
          virtualisation.cores = mkForce 8;
          virtualisation.memorySize = mkForce 8192;
          virtualisation.diskSize = mkForce (64 * 1024);
        };
        ephemeral = true;
        maxJobs = 8;
        workingDirectory = "/var/lib/linux-builder";
      };

      # Enable with launchctl
      launchd.daemons.linux-builder.serviceConfig.RunAtLoad = mkForce false;
      launchd.daemons.linux-builder.serviceConfig.KeepAlive = mkForce false;
    };
}
