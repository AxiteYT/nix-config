{
  lib,
  appimageTools,
  fetchurl,
  makeWrapper,
}:
let
  pname = "social-stream-ninja";
  version = "0.4.73";
  src = fetchurl {
    url = "https://github.com/steveseguin/social_stream/releases/download/v${version}/socialstreamninja_linux_v${version}_x86_64.AppImage";
    hash = "sha256-lb4QY4b/zZvnn0vR3BdIzBPV9Awx8PCXdakvWytKycA=";
  };
  extracted = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    install -Dm444 ${extracted}/*.desktop $out/share/applications/social-stream-ninja.desktop
    substituteInPlace $out/share/applications/social-stream-ninja.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=social-stream-ninja'
    install -Dm444 ${extracted}/*.png $out/share/icons/hicolor/512x512/apps/socialstreamninja.png
    # Electron does not select a secure password store automatically on Hyprland.
    wrapProgram $out/bin/social-stream-ninja \
      --add-flags '--password-store=gnome-libsecret'
  '';

  meta = {
    description = "Combined livestream chat, overlays, and audience interaction tools";
    homepage = "https://github.com/steveseguin/social_stream";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
