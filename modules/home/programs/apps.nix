{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  home = {
    packages = [
      # browsers & chat
      (inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        wrapFirefox =
          browser: args:
          pkgs.wrapFirefox browser (
            args
            // {
              extraPrefs = ''
                defaultPref("widget.use-xdg-desktop-portal.file-picker", 1);
              '';
            }
          );
      })
      pkgs.myPkgs.launch-zen-vesktop
      pkgs.myPkgs.vesktop-wrapped
      pkgs.myPkgs.zapfast
      pkgs.myPkgs.mailspring-wrapped

      # files & readers
      pkgs.nomacs
      pkgs.sioyek
      pkgs.readest
      pkgs.transmission_4-qt

      # screenshots & media
      inputs.metrolist.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.grim
      pkgs.slurp
      pkgs.satty
      pkgs.cava
      pkgs.pwvucontrol
      pkgs.ffmpeg
      pkgs.oxipng
      pkgs.handy
      pkgs.wtype
      pkgs.dotool
      pkgs.photocraft

      # dev tools
      pkgs.gcc
      pkgs.rustc
      pkgs.cargo
      pkgs.rustfmt
      pkgs.clippy
      pkgs.rust-script
      (pkgs.python3.withPackages (ps: [ ps.mutagen ]))
      pkgs.just
      pkgs.taplo
      pkgs.typst
      pkgs.tinymist

      # cli utilities
      pkgs.bottom
      pkgs.chafa
      pkgs.dua
      pkgs.skim
      pkgs.sem
      pkgs.tealdeer

      # compression
      pkgs.zip
      pkgs.unzip
      pkgs.unrar
      pkgs.p7zip
      pkgs.unar
      pkgs.gnutar
      pkgs.xz
      pkgs.gzip
      pkgs.bzip2
      pkgs.zstd

      # keyring
      pkgs.seahorse
      pkgs.libsecret
    ];

    file.".cargo/config.toml" = {
      source = config.lib.my.dotfile "cargo/config.toml";
      force = true;
    };

    activation.installMailspringTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      theme_dir="$HOME/.config/Mailspring/packages/Catppuccin-Mocha"
      run mkdir -p "$HOME/.config/Mailspring/packages"
      run rm -rf "$theme_dir"
      run cp -r ${
        pkgs.fetchFromGitHub {
          owner = "catppuccin";
          repo = "mailspring";
          rev = "5c4e860812950759ba1af1bf144871a0828a44cd";
          hash = "sha256-FoJhgmiuHsKrZ24rc8kPJMi6fqL6CMdH7u+keLOuBvI=";
        }
      }/src/Catppuccin-Mocha "$theme_dir"
      run chmod -R u+w "$theme_dir"
    '';
  };

  programs = {
    yt-dlp = {
      enable = true;
      package = pkgs.myPkgs.yt-dlp-wrapped;
      settings = {
        extractor-args = "youtube:player_client=android,web";
      };
    };

    obs-studio.enable = true;
    uv.enable = true;

    vscode = {
      enable = true;
      profiles.default.extensions = [ pkgs.vscode-extensions.mvllow.rose-pine ];
    };
  };

  xdg.configFile."satty/config.toml".text = ''
    [general]
    output-filename = "~/Pictures/Screenshots/%Y-%m/satty-%Y%m%d-%H%M%S.png"
  '';
}
