{ self, inputs, ... }: {
  flake.modules.nixos.asahi-sys-conf =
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
        optionals
        mkForce
        ;
      cfg = config.sys.asahi;
    in
    {
      imports = [
        inputs.nixos-apple-silicon.nixosModules.default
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
        };

        # Utils
        environment.systemPackages = optionals cfg.utils.enable (
          with pkgs;
          [
            asahi-bless
            asahi-nvram
          ]
        );
      };
    };
}
