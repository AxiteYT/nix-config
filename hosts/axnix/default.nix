{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  pkgsStable = import inputs.nixpkgs-stable {
    system = pkgs.stdenv.hostPlatform.system;
    config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
    };
  };
in
{
  imports = [
    ./openrgb.nix
    ./kernel.nix
    ./network-config.nix
  ];

  nixpkgs.overlays = [
    inputs.mcp-nixos.overlays.default
    (_: prev: {
      /*
        UDisks regenerates gtk-doc inputs during build/check. Running those
        targets in parallel can remove udisks2-sections.txt while it is read.
      */
      udisks = prev.udisks.overrideAttrs {
        enableParallelBuilding = false;
      };
    })
  ];

  # System Packages
  environment.systemPackages = with pkgs; [
    (pkgs.bottles.override { removeWarningPopup = true; })
    amethyst-mod-manager
    blender
    bolt-launcher
    cifs-utils
    codex
    (callPackage (inputs.discord-phoenix-src + "/pkgs/by-name/di/discord-phoenix/package.nix") {
      channel = "stable";
    })
    discord-rpc
    dolphin-emu
    (pkgs.ffmpeg-full.override {
      withUnfree = true;
      withVaapi = true;
      withDrm = true;
      withAmf = true;
      withOpencl = true;
      withVulkan = true;
    })
    filezilla
    flameshot
    gh
    gimp
    git
    github-desktop
    glogg
    gparted
    # FFmpeg 8.1.4 already includes HandBrake's A26 subtitle fix.
    (handbrake.overrideAttrs (old: {
      buildInputs = map (
        dep:
        if dep == handbrake.ffmpeg-hb then
          dep.overrideAttrs (ffmpeg: {
            patches = builtins.filter (
              patch: !(lib.hasPrefix "A26-avformat-movenc-" (baseNameOf (toString patch)))
            ) ffmpeg.patches;
          })
        else
          dep
      ) old.buildInputs;
    }))
    inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.desktop
    input-remapper
    (callPackage ../../pkgs/hytale-launcher { upstream = inputs.hytale-launcher; })
    mcp-nixos
    jellyfin-desktop
    qdirstat
    kdePackages.ark
    killall
    pkgsStable.libreoffice
    lm_sensors
    lmstudio
    lutris
    nixfmt
    nixpkgs-fmt
    nodejs
    ntfs3g
    obsidian
    openresolv
    p7zip
    patchelf
    piper
    postman
    powershell
    prismlauncher
    protonup-qt
    remmina
    pkgsStable.rpcs3
    ryubing
    spotify
    social-stream-ninja
    streamcontroller
    stress-ng
    unityhub
    vim
    vinegar
    virt-viewer
    wgnord
    winetricks
    wineWow64Packages.stable
    wineWow64Packages.waylandFull
    wireguard-tools
    xemu
    xdotool
    xprop
    xrandr
    xwininfo
    yad
  ];

  # Git
  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  # Thunderbird
  programs.thunderbird = {
    enable = true;
  };

  # OBS Config
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-aitum-multistream
      obs-backgroundremoval
      obs-gstreamer
      obs-teleport
      obs-vaapi
      obs-vkcapture
      wlrobs
    ];
  };

  # nix-ld
  programs.nix-ld = {
    enable = true;
  };

  # Virtualisation
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };
    spiceUSBRedirection.enable = true;
  };
  programs.virt-manager.enable = true;

  # SSH
  services.gnome.gcr-ssh-agent.enable = false;
  programs.ssh.startAgent = true;

  # Syncthing
  services.syncthing = {
    enable = true;

    user = "axite";
    group = "users";

    dataDir = "/home/axite/.local/state/syncthing";
    configDir = "/home/axite/.config/syncthing";

    openDefaultPorts = true;
  };

  # Enable ratbag daemon
  services.ratbagd.enable = true;

  # Enable GNOME Keyring
  services.gnome.gnome-keyring.enable = true;

  # Open Razer
  users.users.axite.extraGroups = [ "openrazer" ];

  # Performance
  powerManagement.cpuFreqGovernor = "performance";
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  disko.devices.disk.main.device = "/dev/nvme0n1";

  system.stateVersion = "25.11";
}
