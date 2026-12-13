{ ... }: {
  flake.modules.hm-generic.git = { pkgs, sys-config, ... }: {
    config = {
      programs.git = {
        enable = true;
        settings = {
          user = {
            email = "oxeylie@gmail.com";
            name = "oxeylie";
            signingKey = sys-config.sops.secrets.ssh-id-ed25519.path;
          };
          gpg.format = "ssh";
          commit.gpgsign = true;
          gpg.ssh.allowedSignersFile = "${pkgs.writeText "allowed-signers" ''
            oxeylie@gmail.com ${builtins.readFile ../../resources/ssh-id-ed25519.pub}
          ''}";
          url = {
            "git@github.com:".insteadOf = "https://github.com/";
            "git@codeberg.org:".insteadOf = "https://codeberg.org/";
          };
          advice.addIgnoredFile = false;
        };
        ignores = [
          "*~"
          ".DS_Store"
        ];
      };

      programs.ssh.settings = {
        "github.com".identityFile = "${sys-config.sops.secrets.ssh-id-ed25519.path}";
        "codeberg.org".identityFile = "${sys-config.sops.secrets.ssh-id-ed25519.path}";
      };
    };
  };
}
