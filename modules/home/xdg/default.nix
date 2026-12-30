{
  config,
  osConfig,
  ...
}:
let
  inherit (osConfig.my) terminal;
in
{
  xdg = {
    desktopEntries = {
      helix = {
        name = "Helix";
        genericName = "Text Editor";
        exec = "${terminal.package}/bin/${terminal.command} start -- hx %F";
        terminal = false;
        categories = [
          "Utility"
          "TextEditor"
        ];
        mimeType = [
          "text/plain"
          "text/markdown"
          "text/rust"
          "text/x-nix"
          "application/json"
          "application/toml"
          "application/yaml"
        ];
        icon = "helix";
      };

      zen-pdf = {
        name = "Zen Browser";
        genericName = "Web Browser";
        exec = "zen --new-window %U";
        terminal = false;
        categories = [
          "Network"
          "WebBrowser"
        ];
        mimeType = [ "application/pdf" ];
        icon = "zen";
      };

      sioyek = {
        name = "Sioyek";
        genericName = "PDF Viewer";
        comment = "PDF viewer for reading research papers and technical books";
        exec = "sioyek --new-instance %f";
        terminal = false;
        categories = [
          "Development"
          "Viewer"
        ];
        mimeType = [ "application/pdf" ];
        icon = "sioyek-icon-linux";
      };
    };

    mimeApps = {
      enable = true;
      associations.added = {
        "application/pdf" = [
          "sioyek.desktop"
          "zen-pdf.desktop"
        ];
      };
      defaultApplications = {
        "application/pdf" = "sioyek.desktop";
        "inode/directory" = "thunar.desktop";
        "text/plain" = "helix.desktop";
        "text/markdown" = "helix.desktop";
        "application/json" = "helix.desktop";
        "application/toml" = "helix.desktop";
        "application/yaml" = "helix.desktop";
        "application/x-yaml" = "helix.desktop";
        "application/xml" = "helix.desktop";
        "text/xml" = "helix.desktop";
        "text/rust" = "helix.desktop";
        "text/x-rust" = "helix.desktop";
        "text/x-nix" = "helix.desktop";
        "text/x-shellscript" = "helix.desktop";
        "text/x-python" = "helix.desktop";
        "text/x-lua" = "helix.desktop";
        "text/javascript" = "helix.desktop";
        "application/javascript" = "helix.desktop";
        "text/typescript" = "helix.desktop";
        "text/vnd.trolltech.linguist" = "helix.desktop";
        "text/css" = "helix.desktop";
        "text/vnd.typst" = "helix.desktop";
        "text/x-csrc" = "helix.desktop";
        "text/x-c++src" = "helix.desktop";
        "text/x-chdr" = "helix.desktop";
        "text/x-c++hdr" = "helix.desktop";
        "text/x-patch" = "helix.desktop";
        "text/x-log" = "helix.desktop";
        "image/jpeg" = "org.nomacs.ImageLounge.desktop";
        "image/png" = "org.nomacs.ImageLounge.desktop";
        "image/webp" = "org.nomacs.ImageLounge.desktop";
        "video/mp4" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
        "video/quicktime" = "mpv.desktop";
        "video/x-msvideo" = "mpv.desktop";
        "video/x-flv" = "mpv.desktop";
        "video/mpeg" = "mpv.desktop";
        "audio/mpeg" = "mpv.desktop";
        "audio/flac" = "mpv.desktop";
        "audio/x-wav" = "mpv.desktop";
        "audio/ogg" = "mpv.desktop";
        "x-scheme-handler/http" = "zen.desktop";
        "x-scheme-handler/https" = "zen.desktop";
        "text/html" = "zen.desktop";
        "x-scheme-handler/discord" = "vesktop.desktop";
        "x-scheme-handler/mailto" = "Mailspring.desktop";
      };
    };

    userDirs = {
      enable = true;
      createDirectories = true;
      projects = "${config.home.homeDirectory}/projects";
    };

    configFile = {
      "Code/User/settings.json".source = config.lib.my.dotfile "vscode/settings.json";
      "Code/User/keybindings.json".source = config.lib.my.dotfile "vscode/keybindings.json";
    };
  };
}
