# Security

No secrets in this repo.

Things that touch credentials or trust boundaries:

- **Desktop keyring**: Desktop app credentials (Mailspring, browser, Git HTTPS) are stored in GNOME Keyring via the FreeDesktop Secret Service, auto-unlocked on login through PAM.
- **Git/Jujutsu identity & SSH signing**: Identity comes from `flake.nix` host metadata (not a secret). [modules/home/programs/vcs.nix](modules/home/programs/vcs.nix) auto-signs Git commits/tags on GitHub remotes and matching-email Jujutsu pushes with `~/.ssh/id_ed25519.pub` — keep private keys out of the repo.
- **Espanso private snippets**: `config/espanso/match/secrets.yml` is gitignored (copy [secrets.yml.example](config/espanso/match/secrets.yml.example)). Keep permissions restricted (`chmod 0600`) and avoid evaluating the flake via `path:.`, which would copy untracked files into world-readable `/nix/store`.
- **Nix daemon trust**: `nix.settings.trusted-users` is restricted to `["root"]`; binary caches are configured system-wide in [modules/nixos/base/default.nix](modules/nixos/base/default.nix).

If you need declarative secret management, use [`sops-nix`](https://github.com/Mic92/sops-nix) or [`agenix`](https://github.com/ryantm/agenix).
