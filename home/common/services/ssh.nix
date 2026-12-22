{ ... }:
let
  module-name = "ssh";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      inherit (lib) optionalAttrs;
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
      inherit (osConfig.sops) secrets;
      darwinKeychainOption = {
        UseKeychain = "yes";
      };
    in
    {
      key = "${module-class}-${module-name}";

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings = {
          FTN-Server = {
            port = 22;
            hostname = "ftnetwork.duckdns.org";
            user = "server";
            identityFile = secrets."ftn/ssh-front".path;
            addKeysToAgent = "yes";
          }
          // optionalAttrs isDarwin darwinKeychainOption;
          FTN-Server-Node = {
            port = 22;
            hostname = "10.0.0.2";
            user = "server";
            proxyJump = "FTN-Server";
            identityFile = secrets."ftn/ssh-node".path;
            addKeysToAgent = "yes";
          }
          // optionalAttrs isDarwin darwinKeychainOption;
          FTN-Camille = {
            port = 22;
            hostname = "ftnetwork.duckdns.org";
            user = "camille";
            identityFile = secrets."ftn/ssh-front".path;
            addKeysToAgent = "yes";
          }
          // optionalAttrs isDarwin darwinKeychainOption;
          "*" = {
            forwardAgent = false;
            serverAliveInterval = 0;
            serverAliveCountMax = 3;
            compression = false;
            addKeysToAgent = "no";
            hashKnownHosts = false;
            userKnownHostsFile = "~/.ssh/known_hosts";
            controlMaster = "no";
            controlPath = "~/.ssh/master-%r@%n:%p";
            controlPersist = "no";
          };
        };
      };
    };
}
