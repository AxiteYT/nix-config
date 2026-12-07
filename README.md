# NixOS fleet

The root flake pins inputs and imports the flake-parts modules explicitly.
`flake-parts/hosts.nix` is the inventory: it shows which profiles, hardware and
features each host uses. `hosts/<name>/` contains machine-specific settings.
`flake-parts/features/` registers named modules; registering a module does not
activate it. Reusable implementation belongs in `modules/nixos/`,
`modules/home/` or `profiles/`. Keep raw package recipes in `pkgs/`.

| Host | Role |
| --- | --- |
| `axnix` | AMD desktop, Hyprland and Home Manager |
| `baitai` | QEMU media server, Jellyfin with Intel QSV |
| `besta` | QEMU media automation, Servarr and qBittorrent |
| `helpanto` | QEMU assistant host, OpenClaw |

Use the outer module's `config.flake.modules` to compose features at flake
level; use NixOS or Home Manager `config` for the evaluated options of that
system. Don't use the evaluated NixOS/Home Manager `config` to decide what to
put in `imports`; use a fixed import plus `lib.mkIf` for conditional settings.
Keep machine choices explicit. For example, Hyprland's shared configuration is
in its NixOS and Home Manager modules; axnix contributes monitor geometry and
autostarts by defining additional entries in `extraLuaFiles`.

## Validation

Stage new files before running Git-flake commands. These commands do not
activate a system or install an image:

```sh
nix flake check --all-systems --no-build --no-write-lock-file
nix flake check --all-systems --no-write-lock-file --print-build-logs
for host in axnix baitai besta helpanto; do
  nix build --no-link --no-write-lock-file ".#nixosConfigurations.$host.config.system.build.toplevel" || exit
done
nix build --no-link --no-write-lock-file .#packages.x86_64-linux.bootable-iso
```

Build checks exercise the generated fleet configuration, qBittorrent startup,
Wofi CSS, OpenRGB settings and local packages. An evaluated derivation is not a
built closure, and neither proves the services work on deployed hardware.

## Deployment constraints

- Disko is destructive. Each host declares its target explicitly; verify the
  real device before ever running Disko. A build does not apply its layout.
- Only encrypted SOPS data belongs under `secrets/`. Consume secrets through
  runtime paths, never through strings interpolated into a derivation. Servers
  use SSH host keys for decryption; axnix uses its root age key.
- Keep `system.stateVersion` and `home.stateVersion` independent of input
  upgrades. Preserve hostnames, addresses, mounts and service state locations.
- The installer deliberately uses stable NixOS modules with the unstable
  kernel. Its driver/filesystem overrides are compatibility decisions, not
  settings for the deployed fleet.
