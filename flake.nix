{
  description = "My personal flake config!";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "nixpkgs/nixos-25.11";

    # Use the Phoenix recipe from nixpkgs PR #600743 until it reaches unstable.
    discord-phoenix-src = {
      url = "github:NixOS/nixpkgs/dba26c616c812554497f4491104157cf53fcd6fb";
      flake = false;
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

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

    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      # The Desktop build patches the patchelf version in Hermes's own nixpkgs pin.
      inputs.flake-parts.follows = "flake-parts";
      inputs.home-manager.follows = "home-manager";
    };

    # ArtCraft Adobe alternatives
    artcraft = {
      url = "github:ipeglin/artcraft-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        inputs.flake-parts.flakeModules.modules
        ./flake-parts/features/foundation.nix
        ./flake-parts/features/desktop.nix
        ./flake-parts/features/media.nix
        ./flake-parts/hosts.nix
        ./flake-parts/installer.nix
        ./flake-parts/checks.nix
      ];
      perSystem = { system, ... }: {
        _module.args.pkgs = import inputs.nixpkgs { inherit system; };
      };
    };
}
