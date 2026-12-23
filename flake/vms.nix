{
  self,
  inputs,
  lib,
  ...
}:
let
  inherit (lib)
    foldl'
    recursiveUpdate
    mapAttrsToList
    optionalAttrs
    ;

  mkGenericVMModule = system: { lib, config, ... }: {
    imports = [ self.modules.generic.sys-conf ];

    virtualisation.vmVariant = {
      users.users.${config.sys.main-user} = {
        hashedPasswordFile = lib.mkForce null;
        initialPassword = "password";
      };
      virtualisation.host.pkgs = inputs.nixpkgs.legacyPackages.${system};
      virtualisation.memorySize = 4096;
      virtualisation.cores = 4;
    };
  };

  mkSpecializedVMModule =
    system:
    {
      "aarch64-darwin".virtualisation.vmVariant.virtualisation.qemu.options = [
        "-accel hvf"
        "-device virtio-gpu-pci,xres=1920,yres=1080"
        "-display cocoa"
        "-device qemu-xhci"
        "-device usb-kbd"
        "-device usb-tablet"
      ];
      "aarch64-linux".virtualisation.vmVariant.virtualisation.qemu.options = [
        "-device virtio-gpu-gl-pci,xres=1920,yres=1080"
        "-display gtk,gl=on"
        "-device qemu-xhci"
        "-device usb-kbd"
        "-device usb-tablet"
      ];
    }
    .${system};

  mkVMsForConfigurations =
    systemConfigurations:
    let
      mergeAttrsList = foldl' recursiveUpdate { };

      mkVMPkg =
        systemConfig: hostSystem:
        (systemConfig.extendModules {
          modules = [
            (mkGenericVMModule hostSystem)
            (mkSpecializedVMModule hostSystem)
          ];
        }).config.system.build.vm;

      mkVMSystems =
        configName: systemConfig:
        let
          inherit (systemConfig.pkgs.stdenv.hostPlatform) isAarch64;
        in
        optionalAttrs isAarch64 {
          aarch64-linux."${configName}-vm" = mkVMPkg systemConfig "aarch64-linux";
          aarch64-darwin."${configName}-vm" = mkVMPkg systemConfig "aarch64-darwin";
        };
    in
    mergeAttrsList (mapAttrsToList mkVMSystems systemConfigurations);
in
{
  flake.packages = mkVMsForConfigurations self.nixosConfigurations;
}
