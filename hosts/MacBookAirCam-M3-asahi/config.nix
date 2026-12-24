{
  self,
  inputs,
  config,
  ...
}:
let
  inherit (inputs.nixpkgs.lib) nixosSystem;
  flake-resources = config.lib.resources;
  hostname = "MacBookAirCam-M3-asahi";
in
{
  flake.modules.nixos."${hostname}-config" = {
    imports = [
      self.modules.nixos.full-config
      self.modules.nixos.asahi-sys-conf
      self.modules.nixos."${hostname}-hardware"
    ];

    networking.hostName = "${hostname}";

    sys = {
      main-user = "camille";
      asahi.utils.enable = true;
      pkgs.additionals.enable = true;
      pkgs.gui.enable = true;
      nix.gc.enable = true;
      data-drive.enable = false;
    };

    wm.enable = true;
    wm.type = "plasma";
    wm.plasma.additionals.enable = true;

    theme.enable = true;

    home-manager.users."camille" = {
      hm = {
        pkgs.additionals.enable = true;
        pkgs.gui.enable = true;
        pkgs.gui.additionals.enable = true;
      };

      desktop.enable = true;
      desktop.user-picture = "${flake-resources.resources}/oxeylie.jpg";
      desktop.type = "plasma";
    };
  };

  flake.nixosConfigurations.${hostname} = nixosSystem {
    system = "aarch64-linux";

    modules = [ self.modules.nixos."${hostname}-config" ];
  };
}
