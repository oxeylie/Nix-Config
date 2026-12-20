{ ... }:
let
  module-name = "data-link";
	module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    {
      pkgs,
      lib,
      osConfig,
      config,
      ...
    }:
    let
      inherit (lib) mkOption types optionalAttrs;
      inherit (osConfig.lib.file) mkOutOfStoreSymlink;
      user = config.home.username;
      cfg = config.hm.data-dir;

      autoLinkedResources = [
        # Directly links ${data-dir.path}/${hm-user}/${file} to ~/${file}
        "Projects"
        "Documents"
        "Movies"
        "Nix-Config"
        "Pictures"
      ];

      linkedResources = {
        "Music/Perso" = "${user}/Music";
      }
      // optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        "Library/Containers/com.isaacmarovitz.Whisky" = "${user}/Apps-Data/Whisky";
        "Library/Application Support/PrismLauncher/instances" = "${user}/Apps-Data/Prism/instances";
        "Library/Application Support/PrismLauncher/accounts.json" = "${user}/Apps-Data/Prism/accounts.json";
        "Library/Application Support/PrismLauncher/iconthemes" = "${user}/Apps-Data/Prism/iconthemes";
        "Library/Application Support/Steam/steamapps" = "${user}/Apps-Data/Steam (Windows)/steamapps";
      };

      linkedHomeFiles =
        with lib;
        genAttrs autoLinkedResources (name: {
          source = mkOutOfStoreSymlink "${cfg.path}/${user}/${name}";
        })
        // mapAttrs' (
          name: value: nameValuePair name { source = mkOutOfStoreSymlink "${cfg.path}/${value}"; }
        ) linkedResources;
    in
    {
      key = "${module-class}-${module-name}";

      options.hm = {
        data-dir = {
          enable = mkOption {
            type = types.bool;
            default = osConfig.sys.data-drive.enable or false;
            description = "Enable linking of resources from a given directory";
          };
          path = mkOption {
            type = types.str;
            default = osConfig.sys.data-drive.path or "";
            description = "Path of the data-dir";
          };
        };
      };

      config = {
        home.file = optionalAttrs cfg.enable linkedHomeFiles;
      };
    };
}
