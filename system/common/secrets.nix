{
  inputs,
  lib,
  config,
  ...
}:
let
  flake-resources = config.lib.resources;

  module-name = "secrets";
  module-class = "generic";
  module =
    {
      _class,
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionals traceValFn;

      mkSecretForUser = user: {
        mode = "0400";
        owner = config.users.users.${user}.name;
      };
      mkPasswordForUser = user: { neededForUsers = true; };

      envKeyPath = builtins.getEnv "SOPS_KEY_FILE";
      infoMsg = (v: "Info: SOPS keyFile set to: ${v}");
      errorMsg = (v: "Error: Empty $SOPS_KEY_FILE env-var, keyFile defaults to: ${v}");
      keyFile =
        if envKeyPath != "" then
          traceValFn infoMsg envKeyPath
        else
          traceValFn errorMsg "${config.users.users.${config.sys.main-user}.home}/.sops-key";
    in
    {
      key = "${module-class}-${module-name}";

      imports =
        optionals (_class == "nixos") [ inputs.sops-nix.nixosModules.sops ]
        ++ optionals (_class == "darwin") [ inputs.sops-nix.darwinModules.sops ];

      environment.systemPackages = [ pkgs.sops ];

      sops = {
        defaultSopsFile = "${flake-resources.secrets}/secrets.yaml";
        age = { inherit keyFile; };
        secrets = {
          "ftn/ssh-front" = mkSecretForUser "camille";
          "ftn/ssh-node" = mkSecretForUser "camille";
          "camille/ssh-id" = mkSecretForUser "camille";
          "camille/github-token" = mkSecretForUser "camille";
          "camille/password" = mkPasswordForUser "camille";
        };
      };
    };
in
{
  flake.modules = lib.genAttrs [ "darwin" "nixos" ] (_: {
    ${module-name} = module;
  });
}
