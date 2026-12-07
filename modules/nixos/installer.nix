{
  modulesPath,
  lib,
  installerKernelPackages,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
  ];

  # Ensure the ISO uses the newest available kernel
  boot.kernelPackages = installerKernelPackages;
  # The 25.11 installer requests a SATA driver absent from the pinned kernel.
  boot.initrd.availableKernelModules.sata_inic162x = lib.mkForce false;
  # Drop ZFS to avoid broken module on newest kernels
  boot.supportedFilesystems = lib.mkForce [
    "btrfs"
    "ext4"
    "f2fs"
    "xfs"
    "vfat"
  ];

  # SSH access for installer: enable sshd and allow root key auth with existing key
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
    };
  };
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINMXEwWst3Kkag14hG+nCtiRX8KHcn6w/rUeZC5Ww7RU axite@axitemedia.com"
  ];

  # Make flake/Nix command available inside the installer environment
  nix.settings.experimental-features = [
    "flakes"
    "nix-command"
  ];
}
