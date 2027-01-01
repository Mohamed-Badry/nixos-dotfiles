# Architecture & Notes

Where things live in this repo, plus custom tweaks and non-default behaviors worth knowing about so nothing feels unexpected.

### Layout

```
.
├── flake.nix                            inputs, host info, system config, packages, dev shells, templates
├── flake.lock
├── justfile                             build, check, format, lint, update, and cleanup commands
├── overlays/
│   └── default.nix                      exposes local packages under pkgs.myPkgs
├── hosts/
│   └── nixos/                           machine-specific config
│       ├── default.nix                  host imports
│       ├── hardware-configuration.nix   generated hardware & initrd config
│       ├── boot.nix                     GRUB bootloader and Sekiro theme
│       ├── storage.nix                  filesystems & Btrfs subvolumes
│       ├── user.nix                     user account & groups
│       └── hardware/
│           ├── nvidia.nix               NVIDIA PRIME offload
│           └── asus.nix                 ASUS quirks (asusd, Wi-Fi blacklist, backlight keys, audio jack)
├── modules/
│   ├── nixos/                           system modules
│   │   ├── base/                        nix settings, caches, zram swap, core CLI tools
│   │   ├── desktop/                     Niri, portals, fonts, GVFS, 32-bit graphics
│   │   └── services/                    PipeWire, keyd, Podman, Espanso, SDDM/Plymouth, responsiveness, v4l2, WARP
│   ├── home/                            Home Manager modules
│   │   ├── desktop/                     Niri config/keybinds, Noctalia config
│   │   ├── programs/                    shell, terminal, agents, apps, media, Thunar, Git & Jujutsu
│   │   ├── services/                    MPD, Espanso link
│   │   ├── theme/                       GTK (adw-gtk3-dark + Noctalia), Qt (Kvantum), Bibata cursor
│   │   └── xdg/                         desktop entries, default apps, user folders
│   └── shared/
│       └── options.nix                  shared host, hardware, and terminal options
├── packages/                            custom packages and scripts (pkgs.myPkgs)
│   ├── default.nix                      collects everything in packages/
│   ├── lib.nix                          raise-or-run focus & wrapper helpers
│   ├── plymouth-theme.nix               Hexa-retro boot splash theme
│   ├── qylock.nix                       Quickshell lockscreen & SDDM theme
│   ├── perfmode/                        ASUS fan/thermal profile CLI (when my.hardware.asus.enable)
│   ├── mailspring/                      Mailspring wrapper (keyring + window focus)
│   ├── vesktop/                         Vesktop wrapper (RPC + Figtree font + window focus)
│   ├── zapfast/                         ZapFast WhatsApp client (pre-built binary + window focus)
│   └── scripts/                         helper scripts for Niri & ASUS hardware
│       ├── autostart-apps.nix           sets up workspaces and launches ZapFast, Vesktop, Zen
│       ├── helix-wrapped.nix            direnv-aware Helix wrapper
│       ├── launch-zen-vesktop.nix       opens Zen + Vesktop together
│       ├── mic-calibrate.nix            sets hardware & noise-cancelled PipeWire mic volumes
│       ├── niri-center.nix              toggles single/focused column centering live
│       ├── niri-maximize-or-unfloat.nix unfloats if needed and maximizes column
│       ├── niri-privacy.nix             toggles comms screencast hiding & unfocused dim
│       ├── raise-or-run.nix             focus/minimize toggle helper for app scripts
│       ├── screenshot-snip.nix          slurp + grim clipboard/Satty snip helper
│       ├── smart-playerctl.nix          switches & controls active media players
│       ├── yt-dlp-wrapped.nix           rewrites `-f bestaudio` to `bestaudio/best`
│       ├── zellij-agent.nix             Zellij agent session resume & alert helper
│       └── asus/                        unified `asus-control` CLI & Aura/profile shims
├── config/                              plain config files used by Home Manager
├── assets/                              screenshots, wallpapers, SDDM video, Plymouth archive
└── templates/                           project flake templates (Python, Rust, web, Typst)
```

### Non-Default Behavior & Things to Know

#### System & Hardware
- **Kernel pinned to LTS/stable (`pkgs.linuxPackages`)**: Set in [boot.nix](hosts/nixos/boot.nix) so NVIDIA drivers don't break on brand-new kernels.
- **GRUB setup**: [boot.nix](hosts/nixos/boot.nix) avoids writing UEFI NVRAM entries and uses the Sekiro theme.
- **Webcam anti-flicker**: [v4l2.nix](modules/nixos/services/v4l2.nix) installs `v4l-utils` and sets the webcam to 50 Hz (`power_line_frequency=1`) when plugged in and after waking from sleep. Remove `./v4l2.nix` from [services/default.nix](modules/nixos/services/default.nix) to disable it.
- **Keyboard remaps (`keyd`)**: [keyd.nix](modules/nixos/services/keyd.nix) maps `j+k` to `Esc` and turns a quick tap of the Super key into `Mod+Shift+Space` (bound to the app launcher in [binds.kdl](modules/home/desktop/niri/binds.kdl)) while keeping `Mod+...` shortcuts (`Mod+A` for Control Center, etc.) working normally. Remove `./keyd.nix` from [services/default.nix](modules/nixos/services/default.nix) if keys behave unexpectedly.
- **Headset mic & noise cancellation**: [pipewire.nix](modules/nixos/services/pipewire.nix) fixes Realtek ALC256 mixer priorities so a plugged-in headset mic is picked over the laptop's built-in mic, adds an RNNoise + LADSPA **Noise Cancelled Mic** (`effect_output.rnnoise`) virtual source, and installs `mic-calibrate` ([mic-calibrate.nix](packages/scripts/mic-calibrate.nix)) to set default mic levels.
- **ASUS laptop quirks**: [asus.nix](hosts/nixos/hardware/asus.nix) enables `asusd`, sets `my.hardware.asus.enable = true`, disables the `mt7921e` Wi-Fi driver, fixes keyboard backlight keys, and enables the ALC256 headset mic fix. Remove `./hardware/asus.nix` from [hosts/nixos/default.nix](hosts/nixos/default.nix) on another laptop to automatically disable `perfmode`, ASUS PipeWire overrides, and Aura/profile hooks.
- **32-bit graphics**: Turned on in [modules/nixos/desktop/niri.nix](modules/nixos/desktop/niri.nix) for older Wine/Proton games.
- **Cloudflare WARP**: Enabled in [warp.nix](modules/nixos/services/warp.nix). You still have to run `warp-cli register` once after a fresh install.

#### Memory & Freezing Prevention
[responsiveness.nix](modules/nixos/services/responsiveness.nix) handles OOM protection and CPU/memory priorities (remove `./responsiveness.nix` from [services/default.nix](modules/nixos/services/default.nix) to turn all of it off):
- **Fast OOM killer (`earlyoom`)**: Replaces `systemd-oomd` (which wasn't monitoring user apps). When RAM and zram swap run low, it kills heavy browser tabs, Electron apps, or compilers first and avoids killing `niri`, Noctalia, PipeWire, or terminals. Desktop notifications appear on kills after a fresh login.
- **Process priorities (`ananicy-cpp` & systemd slices)**: Keeps `niri`, Noctalia, audio, and editors responsive while throttling compilers and `nix` rebuilds in the background.
- **No `rtkit-daemon`**: Audio permissions come from `@audio` group limits instead of `rtkit`, because `rtkit` killed `zapfast` whenever it played sound. (Takes effect for user services after logging out and back in.)
- **Zram swap**: [base/default.nix](modules/nixos/base/default.nix) sets up 50% compressed RAM swap (`zram`) with no swap partition, and [responsiveness.nix](modules/nixos/services/responsiveness.nix) tunes Linux memory settings so zram swaps cleanly before disk caches freeze the UI.

#### Desktop & Apps
- **Noctalia transparency patch**: [modules/home/desktop/noctalia.nix](modules/home/desktop/noctalia.nix) patches Noctalia's source code so inner cards, buttons, text inputs, wallpaper folders, and plugin panels are see-through enough for Niri's blur to show through instead of looking like solid blocks. Because of this patch, Nix compiles Noctalia locally (~10 minutes) whenever Noctalia updates or the patch changes instead of using Cachix.
- **Noctalia config vs GUI settings**: [config/noctalia/config.toml](config/noctalia/config.toml) configures the top bar, auto-hiding bottom taskbar bar, desktop widgets, idle timers, and Rosé Pine theme (verified on build via `checkConfig`). Anything you change in the Settings app gets saved in `~/.local/state/noctalia/settings.toml` and overrides `config.toml` until copied into the repo.
- **Niri blur & focus border fix**: [config.kdl](modules/home/desktop/niri/config.kdl) and [theme.kdl](modules/home/desktop/niri/theme.kdl) enable rounded corners, background blur on WezTerm, Thunar, scratchpad, and Noctalia Settings, and `draw-border-with-background false` so Niri's focus border doesn't fill in behind see-through windows when focused.
- **File picker & recent files**: [modules/nixos/desktop/niri.nix](modules/nixos/desktop/niri.nix) disables `programs.niri.useNautilus` so `org.freedesktop.impl.portal.FileChooser` routes to `xdg-desktop-portal-gtk` (~12 MiB, instant) while keeping `xdg-desktop-portal-gnome` for screencasts, and sets `GSK_RENDERER=opengl` so GTK4 apps don't wake the suspended NVIDIA dGPU via Vulkan. Qt (`standard_dialogs=xdgdesktopportal` in [theme/default.nix](modules/home/theme/default.nix)), Zen ([apps.nix](modules/home/programs/apps.nix)), Electron, and ZapFast all share the same portal, and recent-files history is disabled across GTK3/GTK4 and DConf.
- **Comms privacy mode (`niri-privacy`)**: [config.kdl](modules/home/desktop/niri/config.kdl) enables [niri-privacy.nix](packages/scripts/niri-privacy.nix) on startup (`niri-privacy on --quiet`), blocking Vesktop, ZapFast, and Mailspring from screencasts and dimming them to `0.04` opacity when unfocused. Toggle with `Mod+Shift+P`.
- **Vesktop wrapper**: [packages/vesktop/default.nix](packages/vesktop/default.nix) updates `~/.config/vesktop/settings/settings.json` on cold startup (skipped if Vesktop is already running) to enable NixOS Rich Presence and QuickCSS, and writes a `:root body { --font: 'figtree'; }` block into `quickCss.css` so Discord keeps Midnight's `figtree` font instead of Noctalia's `JetBrainsMono Nerd Font`.
- **Mailspring wrapper & theme**: [packages/mailspring/default.nix](packages/mailspring/default.nix) pins Mailspring to the prebuilt `1.26.2` `.deb` (using upstream's bundled Electron instead of nixpkgs's `electron_44` source build) and launches it with `--password-store=gnome-libsecret`, while [apps.nix](modules/home/programs/apps.nix) copies the Catppuccin Mocha theme into `~/.config/Mailspring/packages/`.
- **Single-window toggle shortcuts**: Launching `vesktop`, `zapfast`, `mailspring`, or `focus-zen` with no arguments focuses or minimizes the open window via [raise-or-run.nix](packages/scripts/raise-or-run.nix) instead of opening a second copy; passing URLs/flags (`mailto:`, `discord://`, etc.) forwards straight to the app.
- **Thunar clipboard image paste**: [thunar.nix](modules/home/programs/thunar.nix) binds `Ctrl+Shift+V` in Thunar to save clipboard images straight into the current folder with a timestamp. Normal `Ctrl+V` still pastes files.
- **MPD & urgent script alerts**: [mpd.nix](modules/home/services/mpd.nix) uses a socket at `~/.config/mpd/socket` instead of a TCP port. Scripts like `smart-playerctl` and the ASUS hotkeys send critical notifications so they still pop up in Do Not Disturb mode.
- **SSH commit signing**: [vcs.nix](modules/home/programs/vcs.nix) auto-signs Git commits/tags on GitHub remotes and Jujutsu pushes matching your configured email using `~/.ssh/id_ed25519.pub`.

#### Flake & Paths
- **Caches & local builds**: Flake inputs follow `nixos-26.11` except `noctalia` and `llm-agents` (kept separate so unpatched inputs hit their binary caches). Patched `noctalia` builds locally, along with small helpers like `perfmode` and `niri-float-sticky`. `trusted-users` stays restricted to `root`; `extra-substituters` and `extra-trusted-public-keys` are declared system-wide in [base/default.nix](modules/nixos/base/default.nix), so unprivileged `just build` uses Cachix after you switch once.
- **Comma (`,`) & global compilers**: `, <cmd>` works out of the box via `nix-index-database` ([base/packages.nix](modules/nixos/base/packages.nix)), and `gcc`/`rustc`/`cargo`/`uv`/`typst` are installed globally in [apps.nix](modules/home/programs/apps.nix) alongside `templates/`.
- **Repo must live at `~/dotfiles`**: Several configs are linked straight to `~/dotfiles` so you can edit them without rebuilding. Moving the repo breaks those links until updated.
- **State versions**: `system.stateVersion` and `home.stateVersion` stay pinned at `"26.05"`. Don't bump them on updates.

### Reusing on Another Machine

Everything under `hosts/nixos/` (plus a few hardware/output names in `config/` and Niri) is tied to this laptop. Shared hardware quirks (`my.hardware.asus.enable`, `my.hardware.nvidia.enable`, `my.hardware.intel.enable`) and `my.terminal` live in [modules/shared/options.nix](modules/shared/options.nix), so removing `hardware/asus.nix` or `hardware/nvidia.nix` automatically turns off the matching PipeWire, Podman, and Home Manager integrations without editing shared modules. See the [Fresh Install guide in README.md](README.md#fresh-install) for step-by-step instructions; in short, update or remove:
- `hosts/nixos/hardware-configuration.nix` - regenerate with `nixos-generate-config`
- `hosts/nixos/storage.nix` & `hosts/nixos/default.nix` - disk UUIDs and Btrfs subvolumes (or remove from `hosts/nixos/default.nix`), plus `my.hardware.intel.enable`
- `modules/home/services/mpd.nix` - `~/Music` symlink points to `/media/${username}/grind/Music` (update if removing `storage.nix`)
- `modules/nixos/base/default.nix` - `time.timeZone` (`Africa/Cairo`)
- `modules/home/programs/vcs.nix` - SSH commit signing expects `~/.ssh/id_ed25519.pub`
- `hosts/nixos/boot.nix` - `efiSysMountPoint` (`/boot/efi` vs `/boot`)
- `hosts/nixos/hardware/nvidia.nix` - GPU PCI bus IDs (`lspci`, or remove from `hosts/nixos/default.nix`)
- `hosts/nixos/hardware/asus.nix` - ASUS quirks (`mt7921e` blacklist, `asusd`, and `my.hardware.asus.enable`)
- `config/noctalia/config.toml` & `modules/home/desktop/niri/config.kdl` - monitor (`eDP-1`), keyboard layout (`us,ara`), and `~/Pictures/` paths
- `config/fastfetch/config.jsonc` - Intel/NVIDIA CPU & GPU string slicing
- `flake.nix` - `username`, `fullName`, `email` (plus keeping the clone at `~/dotfiles`)

### Manually Pinned Packages

`just update` (`nix flake update`) updates `nixpkgs` and flake inputs; these are pinned in Nix files and have to be bumped by hand:

| Item | Location | What it is | How to Update |
| :--- | :--- | :--- | :--- |
| **ZapFast** | [packages/zapfast/default.nix](packages/zapfast/default.nix) | Pre-built WhatsApp client | Bump `version` and tarball `hash` |
| **Zellij Attention** | [modules/home/programs/terminal.nix](modules/home/programs/terminal.nix) | Zellij pane attention plugin | Bump release URL version and `hash` |
| **perfmode** | [packages/perfmode/default.nix](packages/perfmode/default.nix) | ASUS fan/thermal profile CLI | Bump Codeberg commit and tarball `hash` |
| **qylock** | [packages/qylock.nix](packages/qylock.nix) | Quickshell lockscreen & SDDM theme | Bump Git `rev` and `hash` |
| **Mailspring** | [packages/mailspring/default.nix](packages/mailspring/default.nix) | Pre-built Mailspring `.deb` (`1.26.2`) | Bump `version` and `.deb` `hash` |
| **Catppuccin Mailspring** | [modules/home/programs/apps.nix](modules/home/programs/apps.nix) | Mailspring Catppuccin theme | Bump GitHub `rev` and `hash` |
| **Sekiro GRUB theme** | [hosts/nixos/boot.nix](hosts/nixos/boot.nix) | GRUB boot menu theme | Bump GitHub `rev` and `hash` |
