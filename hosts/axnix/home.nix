{ lib, pkgs, ... }:

{
  imports = [
    ../../modules/home/btop
    ../../modules/home/brave
    ../../modules/home/codium
    ../../modules/home/easyeffects
    ../../modules/home/mimeapps
    ../../modules/home/pavucontrol
    ../../modules/home/satty
    ../../modules/home/zsh
  ];

  home = {
    username = "axite";
    homeDirectory = "/home/axite";
    stateVersion = "25.11";

    file.".config/kwalletrc".text = ''
      [Wallet]
      Enabled=false
    '';
  };
  programs.home-manager.enable = true;
  stylix.targets.rofi.enable = false;
  qt.kvantum.enable = lib.mkForce false;

  gtk = {
    enable = true;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
  };
  # Enable XDG support so desktop entries are placed in ~/.local/share/applications.
  xdg.enable = true;
}
