{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake.modules) nixos homeManager;
  hardware = ../modules/nixos/hardware;
  mkHost =
    modules:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      inherit modules;
    };
in
{
  flake.nixosConfigurations = lib.mapAttrs (_: mkHost) {
    axnix = [
      nixos.common
      ../hosts/axnix
      nixos.desktop
      (hardware + /amd)
      (hardware + /keychron)
      (hardware + /openrazer)
      nixos.steam
      nixos.artcraft
      nixos.media-library
      nixos.disko
      {
        home-manager.users.axite.imports = [
          ../hosts/axnix/home.nix
          homeManager.hyprland
          ../hosts/axnix/hyprland.nix
        ];
      }
    ];
    baitai = [
      nixos.common
      nixos.server
      ../hosts/baitai
      nixos.jellyfin
      nixos.media-library
      nixos.disko
      inputs.home-manager.nixosModules.home-manager
    ];
    besta = [
      nixos.common
      nixos.server
      ../hosts/besta
      nixos.servarr
      nixos.media-library
      nixos.disko
      inputs.home-manager.nixosModules.home-manager
    ];
    helpanto = [
      nixos.common
      nixos.server
      ../hosts/helpanto
      nixos.openclaw
      nixos.disko
    ];
  };
}
