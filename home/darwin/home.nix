{ self, ... }: {
  flake.modules.homeManager.darwin-home =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionalAttrs optionals;
      cfg = config.hm.pkgs;
    in
    {
      imports = [ self.modules.homeManager.generic-home ];

      home.packages =
        with pkgs;
        optionals cfg.gui.enable (
          [
            iina
            hexfiend
            the-unarchiver
            suspicious-package
          ]
          ++ optionals cfg.gui.additionals.enable [
            utm
          ]
        );

      targets.darwin.copyApps.enable = false;
      targets.darwin.linkApps.enable = true;

      hm.fastfetch = optionalAttrs (config ? hm.fastfetch) {
        logo = pkgs.writeText "fastfetch-logo.txt" ''
                   $1 ▗▄▄▄       $2▗▄▄▄▄    ▄▄▄▖
                   $1 ▜███▙       $2▜███▙  ▟███▛
                    $1 ▜███▙       $2▜███▙▟███▛
                     $1 ▜███▙       $2▜██████▛
              $1 ▟█████████████████▙ $2▜████▛    $3 ▟▙
             $1 ▟███████████████████▙ $2▜███▙   $3 ▟██▙
                    $6 ▄▄▄▄▖      $8.:'  $2▜███▙  $3▟███▛
                   $6 ▟███▛   $8__ :'__   $2▜██▛ $3▟███▛
                  $6 ▟███▛ $8.CMMMR-'MMMD. $2▜▛ $3▟███▛
          $6▟███████████▛ $8:X|$7Nix•$8|XXX:"'  $3 ▟██████████▙
          $6▜██████████▛  $8:X|$7Darwin$8|:    $3 ▟███████████▛
               $6 ▟███▛ $5▟▙ $8:MMMMMMMMMRn;$3 ▟███▛
              $6 ▟███▛ $5▟██▙ $8":EE:-:EE:'$3 ▟███▛
             $6 ▟███▛  $5▜███▙           $3▝▀▀▀▀
             $6 ▜██▛   $5 ▜███▙ $4▜██████████████████▛
              $6 ▜▛    $5 ▟████▙ $4▜████████████████▛
                    $5 ▟██████▙      $4 ▜███▙
                   $5 ▟███▛▜███▙      $4 ▜███▙
                  $5 ▟███▛  ▜███▙      $4 ▜███▙
                  $5 ▝▀▀▀    ▀▀▀▀▘      $4 ▀▀▀▘'';
        os-string = ''|\/|acOS '';
      };
    };
}
