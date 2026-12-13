{ ... }: {
  flake.modules.hm-darwin.home =
    {
      pkgs,
      lib,
      sys-config,
      ...
    }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.hm = {
        external-drive = {
          enable = mkOption {
            type = types.bool;
            default = sys-config.sys.external-drive.enable or false;
            description = "Enable linking of external-drive";
          };
          path = mkOption {
            type = types.str;
            default = sys-config.sys.external-drive.path or "";
            description = "Mount point for the shared disk";
          };
        };
      };

      config = {
        hm.fastfetch.logo = pkgs.writeText "fastfetch-logo.txt" ''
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
        hm.fastfetch.os-string = "/\\/\\acOS ";

      };
    };
}
