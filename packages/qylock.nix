{
  lib,
  stdenvNoCC,
  fetchgit,
  makeWrapper,
  gst_all_1,
  kdePackages,
  quickshell,
  psmisc,
  systemd,
  coreutils,
}:
let
  src = fetchgit {
    url = "https://github.com/Darkkal44/qylock.git";
    rev = "f6561e2ceae33f26e5e660742a5df2f725cbe514";
    sparseCheckout = [
      "themes/sword"
      "quickshell-lockscreen"
    ];
    hash = "sha256-CHDVHvXI5uO546+jr94uWFUXH5b2S22PVYWXFhOCw48=";
  };

  backgroundVideoQml = ''
    import QtQuick
    import QtQuick.Window
    import QtMultimedia

    Item {
        readonly property real s: Screen.height / 768
        anchors.fill: parent
        MediaPlayer {
            id: mediaplayer
            source: "bg.mp4"
            autoPlay: true
            loops: MediaPlayer.Infinite
            videoOutput: videoOutput
        }
        VideoOutput {
            id: videoOutput
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectCrop
        }
        Image {
            id: placeholder
            source: "bg.jpg"
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            opacity: (mediaplayer.playbackState === MediaPlayer.PlayingState && mediaplayer.position > 100) ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 400 } }
        }
    }
  '';

  gstreamerPlugins = with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
  ];

  qmlPath = lib.makeSearchPath "lib/qt-6/qml" [
    kdePackages.qt5compat
    kdePackages.qtdeclarative
    kdePackages.qtmultimedia
    kdePackages.qtsvg
  ];

  qtPluginPath = lib.makeSearchPath "lib/qt-6/plugins" [
    kdePackages.qtbase
    kdePackages.qtdeclarative
    kdePackages.qtmultimedia
    kdePackages.qtsvg
  ];
  sddmTheme = stdenvNoCC.mkDerivation {
    pname = "qylock-sddm-themes";
    version = "f6561e2c";
    inherit src;
    dontBuild = true;
    installPhase = ''
      mkdir -p $out/share/sddm/themes
      cp -r themes/. $out/share/sddm/themes/
      rm -f $out/share/sddm/themes/sword/bg.mp4
      ln -s ${../assets/sddm/sword-4k.mp4} $out/share/sddm/themes/sword/bg.mp4
      cp ${../assets/sddm/bg.jpg} $out/share/sddm/themes/sword/bg.jpg
      cat > $out/share/sddm/themes/sword/BackgroundVideo.qml <<'QML'
      ${backgroundVideoQml}
      QML
    '';
    passthru = { inherit gstreamerPlugins; };
    meta = {
      description = "Qylock SDDM theme with custom sword background";
      homepage = "https://github.com/Darkkal44/qylock";
      platforms = lib.platforms.linux;
    };
  };
in
{
  inherit sddmTheme;

  lock = stdenvNoCC.mkDerivation {
    pname = "qylock-lock";
    version = "f6561e2c";
    inherit src;
    nativeBuildInputs = [ makeWrapper ];
    dontBuild = true;
    installPhase = ''
                  mkdir -p $out/share/qylock $out/bin
                  cp -r quickshell-lockscreen/. $out/share/qylock/

                  makeWrapper $out/share/qylock/lock.sh $out/bin/qylock-lock \
                    --set QS_THEME sword \
                    --set QYLOCK_THEMES_ROOT ${sddmTheme}/share/sddm/themes \
                    --set XDG_SESSION_TYPE wayland \
                    --suffix QML2_IMPORT_PATH : ${qmlPath} \
                    --suffix QML_IMPORT_PATH : ${qmlPath} \
                    --suffix QT_PLUGIN_PATH : ${qtPluginPath} \
                    --set QT_MEDIA_BACKEND gstreamer \
                    --suffix GST_PLUGIN_SYSTEM_PATH_1_0 : ${
                      lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gstreamerPlugins
                    } \
                    --prefix PATH : ${
                      lib.makeBinPath [
                        quickshell
                        psmisc
                        systemd
                        coreutils
                      ]
                    }

                  substituteInPlace $out/share/qylock/lock.sh \
                    --replace-fail \
                      'CONFIG_FILE="$HOME/.config/qylock/theme"
      if [ -n "$1" ]; then
          export QS_THEME="$1"
      elif [ -f "$CONFIG_FILE" ]; then
          export QS_THEME=$(cat "$CONFIG_FILE")
      else
          export QS_THEME="nier-automata"
      fi' \
                      'if [ -n "$1" ]; then export QS_THEME="$1"; fi' \
                    --replace-fail \
                      'if [ -d "$DIR/../themes" ] && [ ! -d "$DIR/themes_link" ]; then
          export QS_THEME_PATH="$DIR/../themes/$QS_THEME"
      else
          export QS_THEME_PATH="$DIR/themes_link/$QS_THEME"
      fi' \
                      'export QS_THEME_PATH="$QYLOCK_THEMES_ROOT/$QS_THEME"'
    '';
    meta = {
      description = "Qylock Quickshell Wayland lockscreen";
      homepage = "https://github.com/Darkkal44/qylock";
      platforms = lib.platforms.linux;
      mainProgram = "qylock-lock";
    };
  };
}
