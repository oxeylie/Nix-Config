{ self, ... }: {
  flake.modules.darwin.sys-pkgs =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib) optionals;
      cfg = config.sys.pkgs;
    in
    {
      imports = [
        self.modules.generic.sys-pkgs
      ];

      config.environment.systemPackages =
        with pkgs;
        [ ]
        ++ optionals cfg.additionals.enable [
          nixos-rebuild
          smc-fuzzer
          palera1n
          # (pkgs.writeShellScriptBin "mount_sftp" ''
          #   [[ -z "$1" ]] && exit 1
          #   ${pkgs.sshfs}/bin/sshfs $1:/ /Volumes/$1 \
          #   	-o reconnect,ServerAliveInterval=15,ServerAliveCountMax=10 \
          #   	-o volname="$1 - SFTP" \
          #   	-o modules=volicon -o iconpath="${../../resources/Shared_Volume.tiff}" \
          #   	''${2:+"-o"} ''${2:+"umask=$2"}
          # '')
        ]
        ++ optionals cfg.gui.enable [
          utm
          iina
        ];
    };
}
