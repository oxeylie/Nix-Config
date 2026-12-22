{ config, ... }:
let
  flake-resources = config.lib.resources;
  module-name = "git";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      osConfig,
      config,
      ...
    }:
    let
      inherit (osConfig.sops) secrets;
      # TODO: allow this to be configured per-user
      user = {
        email = "oxeylie@gmail.com";
        name = "oxeylie";
        login = config.home.username;
        private-key = secrets."camille/ssh-id".path;
        public-key = "${flake-resources.secrets}/${user.login}-ssh-id.pub";
      };
    in
    {
      key = "${module-class}-${module-name}";

      programs.git = {
        enable = true;
        settings = {
          user = {
            inherit (user) email name;
            signingKey = user.private-key;
          };

          commit.gpgsign = true;
          gpg.format = "ssh";
          gpg.ssh.allowedSignersFile = "${pkgs.writeText "allowed-signers" ''
            ${user.email} ${builtins.readFile user.public-key}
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
        "github.com".identityFile = user.private-key;
        "codeberg.org".identityFile = user.private-key;
      };
    };
}
