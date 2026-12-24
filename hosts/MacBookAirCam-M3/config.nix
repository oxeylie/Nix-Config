{
  self,
  inputs,
  config,
  ...
}:
let
  inherit (inputs.nix-darwin.lib) darwinSystem;
  flake-resources = config.lib.resources;
  hostname = "MacBookAirCam-M3";
in
{
  flake.modules.darwin."${hostname}-config" = {
    imports = [ self.modules.darwin.full-config ];

    networking.hostName = "${hostname}";

    sys = {
      darwin.enable = true;
      main-user = "camille";
      defaults.enable = true;
      pkgs.additionals.enable = true;
      pkgs.gui.enable = true;
      homebrew = {
        enable = true;
        casks.enable = true;
        brews.enable = true;
        mas.enable = true;
      };
      data-drive.enable = true;
      data-drive.path = "/Volumes/Data";
      nix.gc.enable = true;
    };

    wm.enable = true;
    wm.type = "yabai";

    theme.enable = true;

    home-manager.users."camille" = {
      hm = {
        pkgs.additionals.enable = true;
        pkgs.gui.enable = true;
        pkgs.gui.additionals.enable = true;
        defaults.enable = true;
      };

      desktop.enable = true;
      desktop.user-picture = "${flake-resources.resources}/oxeylie.jpg";
      desktop.type = "yabai-skhd";
      desktop.status-bar.enable = true;
    };
  };

  flake.darwinConfigurations.${hostname} = darwinSystem {
    system = "aarch64-darwin";

    modules = [ self.modules.darwin."${hostname}-config" ];
  };
}
