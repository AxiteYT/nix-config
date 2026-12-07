{ config, pkgs, ... }:
{
  services.sonarr = {
    enable = true;
    group = "servarr";
    openFirewall = true;
  };
  systemd.services.sonarr.unitConfig.RequiresMountsFor = [ config.axite.mediaLibrary.mountPoint ];
}
