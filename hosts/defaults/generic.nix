{ self, ... }:
{
  flake.modules.generic.minimal-config =
    { _class, ... }:
    {
      imports =
        (with self.modules.generic; [
          tack
          pkgs
          theme
          gruvbox-theme
        ])
        # Import based on the context of module evaluation (_class = "nixos" or "darwin")
        ++ (with self.modules.${_class}; [
          secrets
          sys-conf
          nix-conf
          sys-pkgs
          home-manager
        ]);

      home-manager.users."camille".imports = with self.modules.homeManager; [
        generic-home
        ssh
        git
        nvim
        zsh
        btop
        fastfetch
        ghostty
        theme
      ];
    };

  flake.modules.generic.full-config = { _class, ... }: {
    imports =
      (with self.modules.generic; [
        minimal-config # Inherit from base configs

        data-drive
      ])
      # Import based on the context of module evaluation (_class = "nixos" or "darwin")
      ++ (with self.modules.${_class}; [ wm ]);

    home-manager.users."camille".imports = with self.modules.homeManager; [
      data-link
      shell-env
      direnv
      desktop
      prismlauncher
      firefox
      alacritty
    ];
  };
}
