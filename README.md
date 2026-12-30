<div align="center">
  <h2>NixOS | Niri | Noctalia</h2>
  <br/><br/>
  <img src="assets/screenshots/desktop.png" alt="Desktop & Bars Preview" width="100%"/>
  <br/><br/>
  <img src="assets/screenshots/terminal.png" alt="Terminal & Fetch Preview" width="100%"/>
</div>

### Stuff

- [NixOS](https://nixos.org/)
- [Niri](https://github.com/YaLTeR/niri)
- [Noctalia](https://github.com/noctalia-dev/noctalia)
- [WezTerm](https://wezfurlong.org/wezterm/)
- [Brush](https://github.com/reubeno/brush)
- [Zellij](https://zellij.dev/)
- [Helix](https://helix-editor.com/)
- [MPD](https://www.musicpd.org/) + [RMPC](https://github.com/mierak/rmpc) + [Cava](https://github.com/karlstav/cava)
- [Yazi](https://github.com/sxyazi/yazi) & [Thunar](https://docs.xfce.org/xfce/thunar/start)

### Keybinds

`Mod + /` for the keymap.

<p align="center">
  <img src="assets/screenshots/keybinds.png" alt="Niri Keymap Cheatsheet" width="100%"/>
</p>

### Layout

```
.
├── flake.nix         entry point: inputs, host metadata, NixOS host, packages, overlays
├── justfile          maintenance recipes
├── hosts/            machine-specific hardware, bootloader, storage, user
├── modules/          NixOS system modules & Home Manager modules
├── packages/         local derivations, wrapped apps, and desktop scripts (pkgs.myPkgs)
├── overlays/         injects pkgs.myPkgs into nixpkgs
├── config/           app config files linked or seeded by Home Manager
├── assets/           binary theme media & screenshots
└── templates/        dev shells for Python, Rust, web, Typst
```

### Commands

Enter the dev shell (`nix develop` or `just develop`) to get `just`, `nixfmt`, `nil`, and `statix`:

| Command | What it does |
| --- | --- |
| `just check` | `nix flake check --no-build --all-systems` |
| `just fmt` | `nix fmt` |
| `just lint` | `statix check .` |
| `just build` | build toplevel without switching |
| `just test` | rebuild into a test profile |
| `just switch` | rebuild and switch |
| `just boot` | rebuild, activate on next boot only |
| `just update` | `nix flake update` |
| `just clean` | keep last 5 generations, run GC |

### Build Notes

- **Noctalia builds from source on your machine (~10 minutes on the first build or after updating Noctalia):** [noctalia.nix](modules/home/desktop/noctalia.nix) patches Noctalia's source so cards, buttons, and panels stay see-through over blurred backgrounds. Because it's modified, Nix can't download the prebuilt binary from Cachix and has to compile it locally. Once built, it stays cached until you update Noctalia or change the patch.
- **Other packages that build or repackage locally:**
  - `perfmode` ([packages/perfmode/default.nix](packages/perfmode/default.nix)) and `niri-float-sticky` ([flake.nix](flake.nix)) compile small helpers from source (quick, a few seconds).
  - `zapfast` ([packages/zapfast/default.nix](packages/zapfast/default.nix)) and `metrolist` ([flake.nix](flake.nix)) repackage prebuilt binaries locally (fast, no compilation).

### Fresh Install

The easiest way to install this setup on a new machine is from an existing basic NixOS install (so your user, password, and `/etc/nixos/hardware-configuration.nix` already exist):

1. **Clone to `~/dotfiles`** (required because several app configs link directly to `~/dotfiles/config/...`):
   ```bash
   git clone https://github.com/Mohamed-Badry/nixos-dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```
2. **Copy your generated hardware config:**
   ```bash
   cp /etc/nixos/hardware-configuration.nix hosts/nixos/hardware-configuration.nix
   ```
3. **Update the machine-specific settings before building:**
   - [flake.nix](flake.nix) - change `username`, `fullName`, and `email` under `hosts.nixos`.
   - [modules/nixos/base/default.nix](modules/nixos/base/default.nix) - update `time.timeZone` (currently `"Africa/Cairo"`).
   - [hosts/nixos/storage.nix](hosts/nixos/storage.nix) - replace with your own extra mounts/subvolumes, or remove `./storage.nix` from [hosts/nixos/default.nix](hosts/nixos/default.nix) (leaving the hardcoded UUIDs will cause boot to fail; if removed, also update the `~/Music` symlink in [modules/home/services/mpd.nix](modules/home/services/mpd.nix)).
   - [hosts/nixos/boot.nix](hosts/nixos/boot.nix) - check `efiSysMountPoint = "/boot/efi"`. Standard NixOS installs mount EFI at `/boot`, so update it to match your `hardware-configuration.nix`.
   - [hosts/nixos/default.nix](hosts/nixos/default.nix) - adjust `my.hardware.intel.enable` if reusing on non-Intel hardware.
   - [hosts/nixos/hardware/nvidia.nix](hosts/nixos/hardware/nvidia.nix) - update `intelBusId` and `nvidiaBusId` (`lspci`), or remove `./hardware/nvidia.nix` from [hosts/nixos/default.nix](hosts/nixos/default.nix) if you don't have hybrid Intel + NVIDIA graphics (automatically disables `nvidia-container-toolkit` in [podman.nix](modules/nixos/services/podman.nix)).
   - [hosts/nixos/hardware/asus.nix](hosts/nixos/hardware/asus.nix) - remove from [hosts/nixos/default.nix](hosts/nixos/default.nix) if not on an ASUS laptop (it blacklists the `mt7921e` Wi-Fi driver and sets `my.hardware.asus.enable = true`; removing it automatically disables `perfmode`, the PipeWire ALC256 override, and ASUS Aura/profile scripts).
   - [config/noctalia/config.toml](config/noctalia/config.toml) & [modules/home/desktop/niri/config.kdl](modules/home/desktop/niri/config.kdl) - replace `eDP-1` with your monitor output name (`niri msg outputs`), adjust the keyboard layout (`us,ara`), and update the wallpaper/avatar paths under `~/Pictures/`.
   - [modules/home/programs/vcs.nix](modules/home/programs/vcs.nix) - Git/Jujutsu SSH signing expects `~/.ssh/id_ed25519.pub` for GitHub commits (generate an SSH key or disable signing before committing to GitHub repos).
4. **Build and switch** (pass `--accept-flake-config` on the first build so Nix uses the Cachix caches from `flake.nix` before your system config enables them):
   ```bash
   sudo nixos-rebuild switch --flake .#nixos --accept-flake-config
   ```
   *(If installing directly from a Live USB with `nixos-install --flake .#nixos`, run `nixos-enter --root /mnt -c 'passwd <username>'` before rebooting since [user.nix](hosts/nixos/user.nix) doesn't set a default password.)*

### Docs

- [ARCHITECTURE.md](ARCHITECTURE.md) - detailed layout, custom behaviors, caveats, machine reuse, and manually pinned packages
- [ASSETS.md](ASSETS.md) - binary theme media under `assets/`
- [SECURITY.md](SECURITY.md) - credential & keyring handling
