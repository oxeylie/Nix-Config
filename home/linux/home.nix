{ self, ... }: {
  flake.modules.hm-linux.home = { ... }: {
    imports = [ self.modules.hm-generic.fastfetch ];

    hm.fastfetch.os-string = ''|\|ixOS  '';
  };
}
