{
  description = "My personal flake config!";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "nixpkgs/nixos-25.11";

    # Flake utils
    flake-utils.url = "github:numtide/flake-utils";

    # Disko
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # SOPS
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home-Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # MCP-NixOS
    mcp-nixos = {
      url = "github:utensils/mcp-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Stylix theming
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # HytaleLauncherFlake
    hytale-launcher.url = "github:TNAZEP/HytaleLauncherFlake";

    # ArtCraft Adobe alternatives
    artcraft = {
      url = "github:ipeglin/artcraft-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-openclaw = {
      url = "github:openclaw/nix-openclaw";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
      inputs.home-manager.follows = "home-manager";
      inputs.nix-openclaw-tools.inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-stable,
      flake-utils,
      disko,
      home-manager,
      hytale-launcher,
      stylix,
      sops-nix,
      ...
    }:

    flake-utils.lib.eachSystem [ "x86_64-linux" ] (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        lib = nixpkgs.lib;

        formatterPkgs = (import (nixpkgs + /ci) { inherit system; }).pkgs;
        formatter = formatterPkgs.treefmt.withConfig {
          # Use the same formatting and lint pipeline as the Nixpkgs flake.
          imports = [ (nixpkgs + /ci/treefmt.nix) ];
          settings.tree-root-file = "flake.nix";
          settings.excludes = [ "secrets/**" ];
        };

        # Force complete derivation evaluation without building a host closure.
        evalCheck =
          name: drv: pkgs.writeText "eval-${name}" (builtins.unsafeDiscardStringContext drv.drvPath);
      in
      {
        inherit formatter;
        checks = {
          formatting = formatter.check self;
          qbittorrent-pre-start = import ./tests/qbittorrent-pre-start.nix { inherit pkgs; };
          wofi-style = import ./tests/wofi-style.nix {
            inherit pkgs;
            style =
              self.nixosConfigurations.axnix.config.home-manager.users.axite.home.file.".config/wofi/style.css".text;
          };
          social-stream-ninja = self.nixosConfigurations.axnix.pkgs.social-stream-ninja;
          mcp-nixos = self.nixosConfigurations.axnix.pkgs.mcp-nixos;
          openrgb-settings = self.nixosConfigurations.axnix.config.system.build.openrgb-settings;
          eval-iso = evalCheck "iso" self.packages.${system}.bootable-iso;
        }
        // lib.mapAttrs' (
          name: host: lib.nameValuePair "eval-${name}" (evalCheck name host.config.system.build.toplevel)
        ) self.nixosConfigurations;
      }
      // lib.optionalAttrs (system == "x86_64-linux") {
        packages.axnix = self.nixosConfigurations.axnix.config.system.build.toplevel;

        packages.bootable-iso =
          (nixpkgs-stable.lib.nixosSystem {
            inherit system;
            modules = [
              (
                { modulesPath, lib, ... }:
                {
                  imports = [
                    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
                  ];

                  # Ensure the ISO uses the newest available kernel
                  boot.kernelPackages = pkgs.linuxPackages_latest;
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
              )
            ];
            specialArgs = { inherit self inputs; };
          }).config.system.build.isoImage;
      }
    )
    // {
      # Overlays

      # Systems
      nixosConfigurations = {
        helpanto = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./systems/common
            ./systems/server
            ./systems/helpanto
            disko.nixosModules.disko
            ./hardware/disk-config
          ];
          specialArgs = { inherit self inputs; };
        };
        axnix = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [

            # Common system config
            ./systems/common

            # System specific config
            ./systems/axnix
            stylix.nixosModules.stylix

            # Disko Setup
            disko.nixosModules.disko
            { disko.devices.disk.main.device = "/dev/nvme0n1"; }
            ./hardware/disk-config

            # Home-manager
            home-manager.nixosModules.home-manager
          ];
          specialArgs = { inherit self inputs; };
        };
        besta = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [

            # Common system config
            ./systems/common

            # Common server config
            ./systems/server

            # System specific config
            ./systems/besta

            # Disko Setup
            disko.nixosModules.disko
            ./hardware/disk-config

            # Home-manager
            home-manager.nixosModules.home-manager
          ];
          specialArgs = { inherit self inputs; };
        };
        baitai = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [

            # Common system config
            ./systems/common

            # Common server config
            ./systems/server

            # System specific config
            ./systems/baitai

            # Disko Setup
            disko.nixosModules.disko
            ./hardware/disk-config

            # Home-manager
            home-manager.nixosModules.home-manager
          ];
          specialArgs = { inherit self inputs; };
        };
      };
    };
}
