{
  lib,
  stdenv,
  fetchurl,
  alsa-lib,
  at-spi2-core,
  autoPatchelfHook,
  cairo,
  cups,
  curl,
  cyrus_sasl,
  db,
  dbus,
  dpkg,
  expat,
  gdk-pixbuf,
  glib,
  gtk3,
  libappindicator-gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libkrb5,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxkbfile,
  libxrandr,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  makeWrapper,
  nspr,
  nss,
  openssl,
  pango,
  systemdLibs,
  wrapGAppsHook3,
  wrapRaiseOrRun,
  zlib,
}:
let
  # Pinned to the prebuilt 1.26.2 .deb with upstream's bundled Electron because
  # nixpkgs 26.11 runs mailspring 1.26.2 on electron_44, which crashes and burns CPU.
  mailspringPinned = stdenv.mkDerivation (finalAttrs: {
    pname = "mailspring";
    version = "1.26.2";

    src = fetchurl {
      url = "https://github.com/Foundry376/Mailspring/releases/download/${finalAttrs.version}/mailspring-${finalAttrs.version}-amd64.deb";
      hash = "sha256-cO0ztwO5APxXkKV6ECBMAuZ5eabrdPS8Qi/KqSUsXiw=";
    };

    nativeBuildInputs = [
      autoPatchelfHook
      dpkg
      makeWrapper
      wrapGAppsHook3
    ];

    buildInputs = [
      alsa-lib
      at-spi2-core
      cairo
      cups
      curl
      cyrus_sasl
      db
      dbus
      expat
      gdk-pixbuf
      glib
      gtk3
      libappindicator-gtk3
      libdrm
      libgbm
      libglvnd
      libkrb5
      libsecret
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxkbfile
      libxrandr
      libxscrnsaver
      libxshmfence
      libxtst
      nspr
      nss
      openssl
      pango
      stdenv.cc.cc.lib
      systemdLibs
      zlib
    ];

    runtimeDependencies = [
      libappindicator-gtk3
      libglvnd
      libsecret
      systemdLibs
    ];

    dontConfigure = true;
    dontBuild = true;
    dontWrapGApps = true;

    unpackPhase = ''
      runHook preUnpack
      dpkg-deb -x "$src" .
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/bin" "$out/share"
      cp -r usr/share/* "$out/share/"

      rm -f "$out/share/mailspring/chrome-sandbox"
      sed -i -E "s#^Exec=(/usr/bin/)?mailspring([[:space:]]|\$)#Exec=$out/bin/mailspring\2#" "$out/share/applications/Mailspring.desktop"

      runHook postInstall
    '';

    postFixup = ''
      makeWrapper "$out/share/mailspring/mailspring" "$out/bin/mailspring" \
        "''${gappsWrapperArgs[@]}" \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"
    '';

    meta = {
      description = "Beautiful, fast and maintained fork of Nylas Mail";
      homepage = "https://getmailspring.com/";
      license = lib.licenses.gpl3Plus;
      platforms = [ "x86_64-linux" ];
      mainProgram = "mailspring";
    };
  });
in
wrapRaiseOrRun {
  name = "mailspring";
  pkg = mailspringPinned;
  raiseOrRunArgs = [ "--close" ];
  extraArgs = [ "--password-store=gnome-libsecret" ];
  desktopFile = "Mailspring.desktop";
}
