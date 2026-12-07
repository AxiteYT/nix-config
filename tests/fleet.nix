{ hosts }:
let
  configFor = host: hosts.${host}.config;
  axnix = configFor "axnix";
  baitai = configFor "baitai";
  besta = configFor "besta";
  helpanto = configFor "helpanto";
  home = axnix.home-manager.users.axite;
  overrideMount = "/mnt/fleet-media-test";
  overriddenBesta =
    (hosts.besta.extendModules {
      modules = [ { axite.mediaLibrary.mountPoint = overrideMount; } ];
    }).config;
  mount = "/media/Baitai";
in
assert
  builtins.attrNames hosts == [
    "axnix"
    "baitai"
    "besta"
    "helpanto"
  ];
assert axnix.system.stateVersion == "25.11" && home.home.stateVersion == "25.11";
assert baitai.system.stateVersion == "25.11" && besta.system.stateVersion == "25.11";
assert helpanto.system.stateVersion == "26.11";
assert axnix.disko.devices.disk.main.device == "/dev/nvme0n1";
assert builtins.all (host: (configFor host).disko.devices.disk.main.device == "/dev/sda") [
  "baitai"
  "besta"
  "helpanto"
];
assert home.wayland.windowManager.hyprland.extraLuaFiles ? "00-monitors";
assert home.wayland.windowManager.hyprland.extraLuaFiles ? "20-autostart";
assert home.services.swaync.enable;
assert baitai.fileSystems.${mount}.device == besta.fileSystems.${mount}.device;
assert builtins.elem mount baitai.systemd.services.jellyfin.unitConfig.RequiresMountsFor;
assert builtins.all
  (service: builtins.elem mount besta.systemd.services.${service}.unitConfig.RequiresMountsFor)
  [
    "bazarr"
    "qbittorrent"
    "radarr"
    "sonarr"
  ];
assert builtins.hasAttr overrideMount overriddenBesta.fileSystems;
assert !(builtins.hasAttr mount overriddenBesta.fileSystems);
assert builtins.elem overrideMount
  overriddenBesta.systemd.services.qbittorrent.unitConfig.RequiresMountsFor;
assert helpanto.services.openclaw-gateway.enable;
assert !(builtins.hasAttr mount helpanto.fileSystems);
true
