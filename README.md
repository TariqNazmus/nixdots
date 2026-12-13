# nixdots

Declarative, multi-host NixOS configuration built with `flake-parts`.

## Cosmic Fleet

Hostnames match their `flake.nixosConfigurations.<name>` keys so plain `nh os switch` resolves the active machine automatically.

| Host         | Role                                              | Architecture                     | Desktop                               | Status  |
| :----------- | :------------------------------------------------ | :------------------------------- | :------------------------------------ | :------ |
| **`quasar`** | Main desktop PC (i7-13700K, RTX 4070 SUPER, Z790) | `x86_64-linux`                   | GNOME (fallback) / Hyprland (planned) | Active  |
| **`comet`**  | Laptop                                            | `x86_64-linux`                   | GNOME / Hyprland                      | Planned |
| **`pulsar`** | Raspberry Pi (always-on node)                     | `aarch64-linux`                  | Headless                              | Planned |
| **`nebula`** | Cloud VPS                                         | `x86_64-linux` / `aarch64-linux` | Headless                              | Planned |

## Repository Architecture

```text
nixdots/
├── flake.nix                  # Inputs + systems (x86_64-linux, aarch64-linux)
├── hosts/
│   ├── flake-module.nix       # Host builder wiring nixosConfigurations.<name>
│   └── quasar/                # Machine-specific config ONLY
│       ├── default.nix        # Hostname, stateVersion, explicit opt-in imports
│       ├── hardware-configuration.nix  # Auto-generated (NEVER hand-edit)
│       ├── storage.nix        # Btrfs compress=zstd, noatime, scrub, fstrim, dirty writeback sysctl
│       ├── bootloader.nix     # Limine + Windows 11 dual-boot entry
│       ├── drivers.nix        # RTX 4070 SUPER, Intel VA-API, Bluetooth, NVIDIA container toolkit
│       └── rgb.nix            # OpenRGB + Intel SMBus / I2C
├── modules/
│   ├── common/                # Auto-imported on ALL hosts (strictly headless-safe)
│   │   ├── default.nix        # Directory auto-importer
│   │   ├── fastfetch.nix      # System info HUD config
│   │   ├── nix.nix            # Flakes, auto-optimise-store, unfree, trusted-users, envfs
│   │   ├── locale.nix         # Asia/Dhaka timezone + en_US.UTF-8
│   │   ├── user.nix           # Base "sadat" user account
│   │   ├── shell.nix          # Fish, Tide, Zellij, process-compose theme, conditional btop-cuda, core CLI tools
│   │   ├── git.nix            # Git + LFS + gh + lazygit (headless-safe)
│   │   ├── nh.nix             # nh flake CLI + weekly GC
│   │   └── zram.nix           # Compressed in-RAM swap
│   ├── desktop/               # Opt-in for GUI hosts only (quasar, comet)
│   │   ├── default.nix        # Imports base, fonts, apps, wezterm (keeps DE opt-in)
│   │   ├── base.nix           # PipeWire, printing, NetworkManager, NIXOS_OZONE_WL, git libsecret
│   │   ├── fonts.nix          # Nerd Fonts, DejaVu symbol fallback, Material Symbols, Noto CJK/Emoji
│   │   ├── apps.nix           # Browsers, LibreOffice, Zathura, qBittorrent
│   │   ├── wezterm.nix        # WezTerm GUI + MidnightQuasar Lua config
│   │   ├── gnome/             # Frozen fallback desktop + locked dconf hot-corner disable
│   │   └── hyprland/          # (planned) Future native-Lua (hyprland.lua) desktop
│   ├── dev/                   # Opt-in for coding machines (quasar, comet)
│   │   ├── default.nix        # direnv, nix-ld, Docker, uv/pnpm/bun, Rust, Typst, dbvisualizer
│   │   └── neovim.nix         # Neovim + Mason/Treesitter deps + wl-clipboard
│   └── services/              # Opt-in per host
│       └── vpn-pia.nix        # PIA WireGuard (5-retry fail-closed) + pia-ks (IPv4 + IPv6 kill switch)
└── templates/                 # Per-project flake devShells (python, web, ...)
```

## Architecture Rules & Recorded Decisions

- **`modules/common/` must stay 100% headless-safe.** Never put GUI apps, fonts, PipeWire, Wayland variables, or GPU drivers in `common/`. Any new host (`pulsar`, `nebula`) must be able to import `common/` cleanly over SSH.
- **Self-contained module packages.** Each module declares the packages it needs; Nix deduplicates identical `/nix/store` paths automatically. If two tools ever require different versions of the same binary, isolate via wrappers (`symlinkJoin` + `makeWrapper`) or per-project `templates/` `mkShell`s rather than global `systemPackages`.
- **CLI vs. GUI terminal split.** Fish, Tide, and Zellij live in `modules/common/shell.nix` (available everywhere, including SSH on Pi/Cloud). WezTerm lives in `modules/desktop/wezterm.nix`.
- **Git `libsecret` belongs to desktop, not `common/`.** `modules/common/git.nix` stays keyring-free so headless hosts do not error on HTTPS pushes. `programs.git.config.credential.helper = "libsecret"` is layered inside `modules/desktop/base.nix`.
- **GPU-agnostic dev modules.** `hardware.nvidia-container-toolkit.enable = true` lives in `hosts/quasar/drivers.nix` instead of `modules/dev/`, so non-NVIDIA laptops and ARM boards can import `modules/dev/` cleanly.
- **Nix-managed user config files overwrite (`L+`).** Dotfiles deployed via `systemd.tmpfiles.rules` (WezTerm, Zellij, `process-compose`) use `L+` symlinks so Nix remains the single source of truth. Never hand-edit `hardware-configuration.nix`—layer filesystem options in `storage.nix`.
- **Scoped PIA + future secrets reminder.** `inputs.pia.nixosModules.default` is imported inside `modules/services/vpn-pia.nix`, not globally in `hosts/flake-module.nix`. `pia-vpn.service` runs with `restartIfChanged = false`, retries transient connect errors up to 5 times, and fails closed into `pia-ks on` (IPv4 + IPv6). Credentials currently sit at `/etc/nixos/pia-credentials` (manual per machine); adopt `sops-nix` or `agenix` before managing secrets across multiple hosts (`comet`, `pulsar`, `nebula`).
- **Multi-arch & `nh` assumption reminder.**
  - `flake.nix` declares both `x86_64-linux` and `aarch64-linux` for `pulsar` and ARM cloud nodes.
  - `modules/common/nh.nix` currently assumes username `sadat` and local repo checkout at `/home/sadat/nixdots`. When adding `pulsar` or `nebula` (especially if deploying remotely instead of building on-device), either make `nh.nix` opt-in or switch remote hosts to `nixos-rebuild --target-host` / `deploy-rs`.
- **GNOME stability rule.** Keep `modules/desktop/gnome/` minimal and known-good so experimental Hyprland work always has an immediate GDM fallback.
- **Flakes ignore untracked files.** Always `git add` any new `.nix` file before running `nh os test` or `nh os switch`.

## Shell Shortcuts (`modules/common/shell.nix`)

| Shortcut | Type  | Expands To                                                                             | Purpose                               |
| :------- | :---- | :------------------------------------------------------------------------------------- | :------------------------------------ |
| `ls`     | Alias | `eza -l --icons --git --group-directories-first --time-style=long-iso`                 | Detailed list with icons & Git status |
| `la`     | Alias | `eza -la --icons --git --group-directories-first --time-style=long-iso`                | Detailed list including dotfiles      |
| `lt`     | Alias | `eza --tree --level=2 --icons`                                                         | Project tree view (2 levels deep)     |
| `lsize`  | Alias | `eza -l --icons --sort=size --reverse --group-directories-first --time-style=long-iso` | Largest files at the top              |
| `l`      | Alias | `eza --grid --icons --group-directories-first`                                         | Compact grid view                     |
| `lg`     | Abbr  | `lazygit`                                                                              | Git TUI (expands inline)              |
| `ld`     | Abbr  | `lazydocker`                                                                           | Docker TUI (expands inline)           |

> Quick check in Fish anytime: run `alias` or `abbr --show`.
