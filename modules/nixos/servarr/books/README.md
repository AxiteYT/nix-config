# Besta book services

Build on Axnix from the repository root. Review the diff before activation.
Do not proceed if the SSH host key is unexpected or the NFS mount is missing.

```sh
export NIX_SSHOPTS="-i $HOME/.ssh/id_ed25519 -o IdentitiesOnly=yes"
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes root@10.10.30.85 'hostname; ls -ld /media/Baitai/{Books/{Manga,Comics/Marvel},Downloads/complete/{books,manga}}; findmnt -T /media/Baitai/Books; df -h /var; ss -ltn'
nix build --no-link --no-write-lock-file .#nixosConfigurations.besta.config.system.build.toplevel
```

Check the host is `besta`, storage is `10.10.40.10:/volume3/Baitai`, ports
8787 and 8090 are free and IDs 2801/2802 are unused on first install.
Besta needs outbound GHCR access on first start; the Nix build does not pull the images.

```sh
nixos-rebuild test --flake .#besta --target-host root@10.10.30.85
ssh -i ~/.ssh/id_ed25519 root@10.10.30.85 'systemctl is-active podman-tankarr podman-mylar3; podman exec --user 2801:2801 tankarr test -w /library && podman exec --user 2802:2802 mylar3 test -w /comics'
```

In a separate Axnix terminal, keep this tunnel running. No new LAN ports are opened.

```sh
ssh -NT -o ExitOnForwardFailure=yes -i ~/.ssh/id_ed25519 -L 8787:127.0.0.1:8787 -L 8090:127.0.0.1:8090 root@10.10.30.85
```

1. Besta handles retrieval only. Jellyfin on Baitai reads the finished libraries
   `/media/Baitai/Books/Manga` and `/media/Baitai/Books/Comics`, not Downloads.
2. On Syno1, make sure SABnzbd categories `tankarr` and `books` output to
   `/volume3/Baitai/Downloads/complete/manga` and
   `/volume3/Baitai/Downloads/complete/books` respectively. Create both directories
   before starting the containers and check SAB can write them.
   Do not change the global download directory.
3. At http://127.0.0.1:8787 change the first-run Tankarr password (on Besta,
   privately inspect `journalctl -u podman-tankarr | grep 'created one'`).
   In Indexers & torrents, add the Prowlarr and SABnzbd API keys, test both,
   enable Usenet and automatic import, and retain downloads during testing.
   Choose English volumes. Leave torrents off until a separate mapping exists.
4. At http://127.0.0.1:8090 set Mylar3 authentication, add your Comic Vine key,
   choose `/comics` and a publisher/series (year) layout. Add a comic-capable
   Newznab feed from Prowlarr using its Besta address, not localhost. Configure
   SAB at `10.10.40.10:8080`, category `books`, with Completed Download Handling,
   separate machines enabled and `/downloads` as the SABnzbd download directory.
   Enable ComicInfo tagging for CBZ files.
5. Test one authorised import per library and open each in Jellyfin. Check existing
   Servarr services. If satisfied, persist from the same Axnix shell:

```sh
nixos-rebuild switch --flake .#besta --target-host root@10.10.30.85
```

To abandon a test before switching, run `/nix/var/nix/profiles/system/bin/switch-to-configuration switch`
as root on Besta. This does not undo data changes. Back up `/var/lib/tankarr`
and `/var/lib/mylar3` with services stopped before upgrading.
Never put credentials in Git, the Nix store or the book share.
