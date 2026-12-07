{ inputs, ... }:
{
  flake.modules.nixos = {
    common = ../../profiles/common.nix;
    server = ../../profiles/server.nix;
    disko.imports = [
      inputs.disko.nixosModules.disko
      ../../modules/nixos/hardware/disk-config
    ];
    openclaw = ../../modules/nixos/openclaw;
  };
}
