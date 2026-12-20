{
  self,
  lib,
  inputs,
  ...
}:
let
  module =
    {
      _class,
      config,
      lib,
      ...
    }:
    let
      inherit (lib) optionals traceValFn;

      env-path = builtins.getEnv "SOPS_KEY_FILE";
      sops-key-path =
        if env-path != "" then
          traceValFn (v: "Info: SOPS keyFile set to: ${v}") env-path
        else
          builtins.trace "Error: No/Empty $SOPS_KEY_FILE env-var, it might mean this flake is evaluated as --pure. This will fail upon rebuild." "~/.sops-key";
    in
    {
      imports =
        optionals (_class == "nixos") [ inputs.sops-nix.nixosModules.sops-nix ]
        ++ optionals (_class == "darwin") [ inputs.sops-nix.darwinModules.sops-nix ];

      sops = {
        # TODO: Complete this
      };
    };
in
{
  flake.modules = lib.genAttrs [ "darwin" "nixos" ] (_: {
    secrets = module;
  });
}
