{
  modulesPath,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  # Import undetected modules
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    inputs.sops-nix.nixosModules.sops
  ];

  nixpkgs = {
    config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
    };
    overlays = [
      (final: _: {
        social-stream-ninja = final.callPackage ../pkgs/social-stream-ninja { };

        # Use stable unar until GNUstep Base builds with Clang 23 on unstable.
        unar = inputs.nixpkgs-stable.legacyPackages.${final.stdenv.hostPlatform.system}.unar;
      })
    ];
  };

  # Sops
  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/root/.config/sops/age/keys.txt";
  };

  systemd.tmpfiles.rules = [
    "d /root/.config/sops/age 0700 root root -"
  ];

  # Enable the Nix command and flakes
  nix.settings.experimental-features = [
    "flakes"
    "nix-command"
  ];

  # Add packages
  environment.systemPackages = with pkgs; [
    age
    btop
    curl
    dig
    dix
    dmidecode
    fastfetch
    gawk
    gitMinimal
    ghostty.terminfo
    home-manager
    htop
    iperf3
    killall
    nh
    ookla-speedtest
    pciutils
    rclone
    rsync
    tmux
    tree
    unrar
    unzip
    usbutils
    wget
  ];

  # Shell Aliases
  programs.bash.shellAliases = {
    cls = "clear";
  };

  # Set TimeZone
  time.timeZone = "Australia/Sydney";

  # Disable IPv6
  networking.enableIPv6 = false;

  networking = {
    # Domain
    domain = "axitemedia.com";
  };

  # Add axite user
  users.users.axite = {
    isNormalUser = true;
    description = "Kyle Smith";
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
    ];
  };

  # Enable SSH
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINMXEwWst3Kkag14hG+nCtiRX8KHcn6w/rUeZC5Ww7RU axite@axitemedia.com"
  ];
  services.openssh = {
    enable = true;
    settings = {
      KbdInteractiveAuthentication = false;
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # Allow all firmware
  hardware.enableAllFirmware = true;

  # Garbage Collection
  nix = {
    optimise = {
      automatic = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 8d";
    };
  };

  # Set kernel to use latest Linux kernel
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
}
