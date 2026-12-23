{
  inputs,
  self,
  lib,
  ...
}:
let
  module =
    { _class, lib, ... }:
    let
      inherit (lib) optionals;
    in
    {
      imports = [
        self.modules.generic.sys-conf
      ]
      ++ optionals (_class == "nixos") [ inputs.home-manager.nixosModules.home-manager ]
      ++ optionals (_class == "darwin") [ inputs.home-manager.darwinModules.home-manager ];

      config.home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "hmbackup";
      };
    };
in
{
  flake.modules = lib.genAttrs [ "darwin" "nixos" ] (_: {
    home-manager = module;
  });
}
