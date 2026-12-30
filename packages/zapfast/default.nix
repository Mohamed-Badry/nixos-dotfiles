{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  libxkbcommon,
  wayland,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  raise-or-run,
  pipewire,
}:
let
  version = "0.23.0";
  runtimeLibs = [
    alsa-lib
    libxkbcommon
    wayland
    libGL
    libx11
    libxcursor
    libxi
    libxrandr
    pipewire
  ];
in
stdenv.mkDerivation {
  pname = "zapfast";
  inherit version;

  src = fetchurl {
    url = "https://github.com/crmne/zapfast/releases/download/v${version}/zapfast-v${version}-x86_64-unknown-linux-gnu.tar.gz";
    hash = "sha256-ToRuRCnt28fbimqdb9Roi8sunGuiublTBb9oJRQmXKA=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
    pipewire
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 zapfast $out/bin/.zapfast-unwrapped
    install -Dm644 packaging/applications/zapfast.desktop $out/share/applications/zapfast.desktop
    install -Dm644 packaging/icons/zapfast.svg $out/share/icons/hicolor/scalable/apps/zapfast.svg

    wrapProgram $out/bin/.zapfast-unwrapped \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}

    printf '#!/usr/bin/env bash\nif [ "$#" -gt 0 ]; then\n  exec "%s/bin/.zapfast-unwrapped" "$@"\nfi\nexec %s --close zapfast "%s/bin/.zapfast-unwrapped"\n' "$out" "${raise-or-run}/bin/raise-or-run" "$out" > $out/bin/zapfast
    chmod +x $out/bin/zapfast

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
}
