{ self, ... }:
let
  module-name = "rpi5-sys-conf";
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
      cfg = config.sys.rpi5;
    in
    {
      key = "${module-class}-${module-name}";

      import = [
        self.modules.nixos.sys-conf
      ];

      options.sys.rpi5 = {
        utils.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Installs usefull utilities realted to rpi5";
        };
      };

      config = {
        # Boot
        boot.loader.systemd-boot.enable = mkForce false;
        boot.loader.efi.canTouchEfiVariables = mkForce false;

        boot.loader.raspberry-pi = {
          enable = true;
          bootloader = "kernel";
        };

        # Hardware
        hardware.i2c.enable = true;

        # Utils
        environment.systemPackages = additionals cfg.utils.enable (
          with pkgs;
          [
            libgpiod
            i2c-tools
            rpi-keyboard-config
            raspberrypi-utils
            busybox
            # config.boot.kernelPackages.kernel.dev
          ]
        );

        # Export pwm to sysfs
        # hardware.raspberry-pi.config.all = {
        #   dt-overlays.pwm = {
        #     enable = true;
        #     params = {
        #       pin = {
        #         enable = true;
        #         value = 18;
        #       };
        #       func = {
        #         enable = true;
        #         value = 2;
        #       };
        #     };
        #   };
        # };

        # boot.kernelPatches = [
        #   {
        #     name = "allow devmem";
        #     patch = null;
        #     structuredExtraConfig = {
        #       STRICT_DEVMEM = lib.kernel.no;
        #       IO_STRICT_DEVMEM = lib.kernel.no;
        #     };
        #   }
        # ];
      };
    };
}
