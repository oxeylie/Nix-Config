{ ... }: {
  flake.modules.hm-generic.ssh =
    {
      pkgs,
      lib,
      sys-config,
      ...
    }:
    let
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
      darwinKeychainOption = {
        UseKeychain = "yes";
      };
    in
    {
      config = {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = {
            FTN-Server = {
              port = 22;
              hostname = "ftnetwork.duckdns.org";
              user = "server";
              identityFile = "${sys-config.sops.secrets."ftn/front-ssh".path}";
              addKeysToAgent = "yes";
            }
            // lib.optionalAttrs isDarwin darwinKeychainOption;
            FTN-Server-Node = {
              port = 22;
              hostname = "10.0.0.2";
              user = "server";
              proxyJump = "FTN-Server";
              identityFile = "${sys-config.sops.secrets."ftn/node-ssh".path}";
              addKeysToAgent = "yes";
            }
            // lib.optionalAttrs isDarwin darwinKeychainOption;
            FTN-Camille = {
              port = 22;
              hostname = "ftnetwork.duckdns.org";
              user = "camille";
              identityFile = "${sys-config.sops.secrets."ftn/front-ssh".path}";
              addKeysToAgent = "yes";
            }
            // lib.optionalAttrs isDarwin darwinKeychainOption;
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
    };
}
