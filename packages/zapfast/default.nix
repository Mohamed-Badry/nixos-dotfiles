{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  alsa-lib,
  dbus,
  libxkbcommon,
  wayland,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  pipewire,
  wrapRaiseOrRun,
}:
let
  runtimeLibs = [
    alsa-lib
    dbus.lib
    libxkbcommon
    wayland
    libGL
    libx11
    libxcursor
    libxi
    libxrandr
    pipewire
  ];

  zapfastUnwrapped = stdenv.mkDerivation (finalAttrs: {
    pname = "zapfast";
    version = "0.23.0";

    src = fetchurl {
      url = "https://github.com/crmne/zapfast/releases/download/v${finalAttrs.version}/zapfast-v${finalAttrs.version}-x86_64-unknown-linux-gnu.tar.gz";
      hash = "sha256-ToRuRCnt28fbimqdb9Roi8sunGuiublTBb9oJRQmXKA=";
    };

    nativeBuildInputs = [
      autoPatchelfHook
    ];

    buildInputs = [
      stdenv.cc.cc.lib
      alsa-lib
      pipewire
    ];

    runtimeDependencies = runtimeLibs;

    installPhase = ''
      runHook preInstall

      install -Dm755 zapfast $out/bin/zapfast
      install -Dm644 packaging/applications/zapfast.desktop $out/share/applications/zapfast.desktop
      install -Dm644 packaging/icons/zapfast.svg $out/share/icons/hicolor/scalable/apps/zapfast.svg

      runHook postInstall
    '';

    meta = {
      description = "Fast native WhatsApp client";
      homepage = "https://zapfast.rocks";
      license = with lib.licenses; [
        mit
        gpl2Only
      ];
      mainProgram = "zapfast";
      platforms = [ "x86_64-linux" ];
    };
  });
in
wrapRaiseOrRun {
  name = "zapfast";
  pkg = zapfastUnwrapped;
  raiseOrRunArgs = [ "--close" ];
}
