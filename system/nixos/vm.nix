{
  flake.modules.nixos.vm = { lib, config, ... }: {
    virtualisation.vmVariant = {
      users.users = lib.genAttrs [ "${config.sys.main-user}" "root" ] (_: {
        hashedPasswordFile = lib.mkForce null;
        initialPassword = "password";
      });
    };
  };
}
