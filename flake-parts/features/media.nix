{
  flake.modules.nixos = {
    media-library = ../../modules/nixos/media/library.nix;
    jellyfin = ../../modules/nixos/jellyfin;
    servarr = ../../modules/nixos/servarr;
  };
}
