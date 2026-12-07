{
  upstream,
  stdenv,
  adwaita-icon-theme,
  symlinkJoin,
}:
let
  launcher = upstream.packages.${stdenv.hostPlatform.system}.default;
in
# Rejoin the pinned launcher and desktop entry without inheriting the
# upstream buildCommand, which embeds an unversioned website favicon.
symlinkJoin {
  inherit (launcher) name paths;
  postBuild = ''
    mkdir -p "$out/share/icons/hicolor/scalable/apps"
    ln -s ${adwaita-icon-theme}/share/icons/Adwaita/symbolic/devices/input-gaming-symbolic.svg \
      "$out/share/icons/hicolor/scalable/apps/hytale-launcher.svg"
    test -e "$out/share/icons/hicolor/scalable/apps/hytale-launcher.svg"
  '';
}
