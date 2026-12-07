{
  config,
  inputs,
  lib,
  self,
  ...
}:
let
  hosts = config.flake.nixosConfigurations;
  workstation = hosts.axnix;
in
{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    let
      formatterPkgs = (import (inputs.nixpkgs + /ci) { inherit system; }).pkgs;
      formatter = formatterPkgs.treefmt.withConfig {
        imports = [ (inputs.nixpkgs + /ci/treefmt.nix) ];
        settings.tree-root-file = "flake.nix";
        settings.excludes = [ "secrets/**" ];
      };
      iso = config.packages.bootable-iso;
      evalCheck =
        name: drv: pkgs.writeText "eval-${name}" (builtins.unsafeDiscardStringContext drv.drvPath);
    in
    {
      inherit formatter;
      packages.axnix = workstation.config.system.build.toplevel;
      checks = {
        formatting = formatter.check self;
        fleet =
          assert import ../tests/fleet.nix { inherit hosts; };
          pkgs.writeText "fleet-contract" "OK";
        qbittorrent-pre-start = import ../tests/qbittorrent-pre-start.nix { inherit pkgs; };
        wofi-style = import ../tests/wofi-style.nix {
          inherit pkgs;
          style = workstation.config.home-manager.users.axite.home.file.".config/wofi/style.css".text;
        };
        social-stream-ninja = workstation.pkgs.social-stream-ninja;
        mcp-nixos = workstation.pkgs.mcp-nixos;
        openrgb-settings = workstation.config.system.build.openrgb-settings;
        eval-iso = evalCheck "iso" iso;
      }
      // lib.mapAttrs' (
        name: host: lib.nameValuePair "eval-${name}" (evalCheck name host.config.system.build.toplevel)
      ) hosts;
    };
}
