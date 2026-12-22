{ self, inputs, ... }:
let
  module-name = "homebrew";
  module-class = "darwin";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, config, ... }:
    let
      inherit (lib)
        mkOption
        types
        optionalString
        mkBefore
        optionals
        mkIf
        ;
      cfg = config.sys.homebrew;
    in
    {
      key = "${module-class}-${module-name}";

      imports = [
        inputs.nix-homebrew.darwinModules.nix-homebrew
        self.modules.generic.sys-conf
      ];

      options.sys.homebrew = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable management of homebrew from nix";
        };
        brews.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Install brews on system";
        };
        casks.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Install casks on system";
        };
        mas.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Install Mac Apps Store apps on system";
        };
      };

      config = {
        nix-homebrew = {
          enable = cfg.enable;
          enableRosetta = true;
          user = config.sys.main-user;
          mutableTaps = false;
          taps = {
            "homebrew/homebrew-core" = inputs.homebrew-core;
            "homebrew/homebrew-cask" = inputs.homebrew-cask;
            "homebrew/homebrew-bundle" = inputs.homebrew-bundle;
            "gromgit/homebrew-fuse" = inputs.homebrew-fuse;
            "waydabber/homebrew-betterdisplay" = inputs.homebrew-betterdisplay;
            "Sirakugir-App/homebrew-sirakugir" = inputs.homebrew-sirakugir;
            "keith/homebrew-formulae" = inputs.homebrew-keith;
            "deskflow/homebrew-tap" = inputs.homebrew-deskflow;
            "saffsanity/homebrew-sill" = inputs.homebrew-sill;
            "nohajc/homebrew-anylinuxfs" = inputs.homebrew-anylinuxfs;
          };
        };

        homebrew = {
          enable = cfg.enable;

          brews = [
            "dyld-shared-cache-extractor"
          ]
          ++ optionals cfg.brews.enable [
            "anylinuxfs"
            "json-c"
            "libunistring"
            "gettext"
            "util-linux"
            "betterdisplaycli"
            "mole"
            "media-control"
          ];

          casks = [
            "font-sf-pro"
            "betterdisplay"
          ]
          ++ optionals cfg.brews.enable [ "macfuse" ]
          ++ optionals cfg.casks.enable [
            "lulu"
            "knockknock"
            "hex-fiend"
            "deskflow"
            "whisky"
            "the-unarchiver"
            "etcher"
            "suspicious-package"
            "protonvpn"
            "sf-symbols"
            "macusb"
            "radix"
            "finetune"
            "sill"
            "ungoogled-chromium"
            "vlc"
            "kid3"
            "gimp"
            "libreoffice"
            "claude"
            "discord"
            "steamcmd"
            "steam"
            "gog-galaxy"
            #"picoscope"
          ];

          masApps = mkIf cfg.mas.enable {
            actions = 1586435171;
            Ferromagnetic = 1546537151;
            Pdf-Gear = 6469021132;
            prettyJsonSafari = 1445328303;
            Xcode = 497799835;
            wBlock = 6746388723;
          };

          taps = map (name: {
            inherit name;
            trusted = true;
          }) (builtins.attrNames config.nix-homebrew.taps);

          onActivation.autoUpdate = true;
          onActivation.upgrade = true;
          onActivation.cleanup = "zap";
        };

        system.activationScripts.homebrew.text = mkBefore (
          "echo -e \"Running Patches for Homebrew bundle...\" >&2 \n"
          + optionalString (builtins.any (c: c.name == "macfuse") config.homebrew.casks) ''
            echo -e "Patching macFuse dependency..." >&2
            touch /usr/local/include/fuse.h
          ''
        );
      };
    };
}
