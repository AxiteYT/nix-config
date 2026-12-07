{ inputs, ... }:
{
  perSystem = { pkgs, system, ... }: {
    packages.bootable-iso =
      (inputs.nixpkgs-stable.lib.nixosSystem {
        inherit system;
        specialArgs.installerKernelPackages = pkgs.linuxPackages_latest;
        modules = [ ../modules/nixos/installer.nix ];
      }).config.system.build.isoImage;
  };
}
