{ self, inputs, ... }:
let
  module-name = "asahi-sys-conf";
  module-class = "nixos";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib)
        mkOption
        types
        additionals
        mkForce
        ;
      cfg = config.sys.asahi;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [
        "${inputs.nixos-apple-silicon}/default.nix"
        self.modules.nixos.sys-conf
      ];

      options.sys.asahi = {
        utils.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Installs usefull utilites related to asahi";
        };
      };

      config = {
        # Boot
        boot.loader.systemd-boot.enable = mkForce true;
        boot.loader.efi.canTouchEfiVariables = mkForce false;

        boot.kernelParams = [ "appledrm.show_notch=1" ];

        # Hardware
        hardware.asahi = {
          enable = true;
          avd.enable = true;
          avd.vaapi-support = false;
          # peripheralFirmwareDirectory = "${inputs.asahi-vendorfw}";
          # inherit (inputs.asahi-vendorfw.lib.hardware.asahi) peripheralFirmwareDirectory;
        };

        # Utils
        environment.systemPackages = additionals cfg.utils.enable (
          with pkgs;
          [
            asahi-bless
            asahi-nvram
          ]
        );
      };
    };
}
