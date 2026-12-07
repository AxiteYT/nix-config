{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos = {
    desktop.imports = [
      ../../profiles/desktop.nix
      inputs.stylix.nixosModules.stylix
      inputs.home-manager.nixosModules.home-manager
      nixos.hyprland
      ../../modules/nixos/flatpak
    ];
    hyprland = ../../modules/nixos/hyprland;
    steam = ../../modules/nixos/steam;
    artcraft = ../../modules/nixos/artcraft;
  };
  flake.modules.homeManager.hyprland = ../../modules/home/hyprland;
}
