# NixOS + Home Manager Repository Guide & Analysis (`NixConfig`)

This document summarizes the architecture, technical choices, user preferences, and security/privacy principles inferred from this repository. It serves as a reference for any agent (or human) working on this configuration.

---

## 1. Overview & Architecture

This repository is a NixOS + Home Manager flake managing the daily-driver machines of user `clement` on **`nixos-unstable`** (`stateVersion = "25.11"`).

### Repository Layout
```text
.
├── flake.nix                         # Flake entrypoint (inputs, hosts, T2 ISO)
├── .sops.yaml                        # age keys and sops-nix encryption rules
├── .lazy.lua                         # Local Snacks.nvim config (show hidden files + expanded tree)
├── .github/workflows/
│   └── build-t2-kernel.yaml          # GitHub Actions CI → Cachix binary cache (T2 kernel)
├── hosts/
│   ├── common/                       # NixOS configuration shared across all hosts
│   │   ├── default.nix               # Home Manager (NixOS module), fonts, PKI blacklist
│   │   ├── users/clement/            # Declarative user account + sops secrets
│   │   ├── optional/                 # Opt-in modules (DEs, networking, Steam, virtualization)
│   │   └── *.nix                     # OpenSSH, sops, zsh, locale, pipewire, keymap, scanner, kdeconnect
│   ├── desktop/                      # Desktop PC (Intel CPU + AMD GPU + Nobara dual-boot)
│   └── macbook-t2/                   # Intel MacBook T2 (LUKS, zram, Cachix, Broadcom firmware)
└── home/
    └── clement/
        ├── default.nix               # Home Manager entrypoint
        └── common/                   # User config (zsh, nh, terminals, firefox, neovim, ai/opencode, kdeconnect)
```

### Flake Inputs (`flake.nix`)
- `nixpkgs`: `nixos-unstable` (`allowUnfree = true` enabled globally).
- `home-manager`: integrated as a NixOS module (`useGlobalPkgs = true`, `useUserPackages = true`, `backupFileExtension = "backup"`).
- `nixos-hardware`: hardware profiles (Intel, AMD, SSD, Apple T2).
- `brcm-firmware`: **private** GitHub repository over SSH (`flake = false`) providing Broadcom firmware for the MacBook T2.
- `sops-nix`: declarative encrypted secrets management (`age`).
- `firefox-addons`: NUR repository (`rycee/nur-expressions`) for Nix-packaged Firefox extensions.

### Declared Hosts & Targets
| Target | Hardware / Role | Highlights |
|---|---|---|
| `desktop` | Intel CPU + AMD Radeon desktop | Btrfs (`@`, `@home`), `systemd-boot` + Nobara dual-boot entry, GPU tools (`vulkan-tools`, `radeontop`). |
| `macbook-t2` | Intel Apple T2 MacBook | Full-disk **LUKS** + Btrfs (`@`, `@home`, `@nix`, `@persist`), `zramSwap` (`lz4`, 50% RAM), injected Broadcom firmware, `rtc_cmos` blacklisted (broken T2 hardware clock → NTP/`systemd-timesyncd`), Cachix cache `my-t2-kernel` + `pre-build-hook` blocking accidental local T2 kernel builds, `keyd` intentionally disabled for Touch Bar `Fn` compatibility, `checkReversePath = false`. |
| `macbook-iso` | Installation ISO | Graphical GNOME Calamares installer with `apple-t2` modules and Broadcom firmware baked in. |

### Nix Workflow & Maintenance
- **Primary CLI**: `nh` (`home/clement/common/nh.nix`), pointing to `~/NixConfig`, with automatic weekly garbage collection (`--keep-since 4d --keep 3`).
- **Nix settings**: `nix-command` + `flakes` enabled, `warn-dirty = false`.
- **T2 Kernel CI**: `.github/workflows/build-t2-kernel.yaml` builds the T2 kernel (`kernel`, `modulesTree`, `configfile`) and pushes to `my-t2-kernel.cachix.org` (triggered on `flake.{nix,lock}` pushes, cron, and hourly `workflow_dispatch` via an external Cloudflare Worker).

---

## 2. Security

The configuration follows a **declarative, least-privilege, defense-in-depth** approach:

- **Secrets Management (`sops-nix` + `age`)**:
  - Per-host encryption configured in `.sops.yaml`, automatically decrypted using OpenSSH Ed25519 host keys (`hosts/common/sops.nix`).
  - User secrets (`hosts/common/users/clement/secrets.yaml`): `clement_password` (`neededForUsers = true`), `homelab_local_domain` (`0400`), `litellm_api_key` (`0400`).
  - Wi-Fi secrets (`hosts/common/optional/network/wifi_home_main_secrets.yaml`): `ssid` and `psk` rendered via `sops.templates` into NetworkManager (`/run/NetworkManager/system-connections/`).
  - **Golden rule**: never store plaintext secrets in the repo or in `/nix/store` (use `sops.templates` or out-of-store generation with `umask 077`).
- **Accounts & Authentication**:
  - `users.mutableUsers = false`: user accounts and passwords are strictly managed by Nix.
  - Extra user groups are assigned defensively via `ifTheyExist` (`hosts/common/users/clement/default.nix`).
- **Hardened OpenSSH (`hosts/common/openssh.nix`)**:
  - `PasswordAuthentication = false`, `PermitRootLogin = "no"`, `StreamLocalBindUnlink = "yes"`.
  - Ed25519 host keys only; `programs.ssh.knownHosts` is auto-populated from each host's public key in the repo.
- **PKI / Certificates (`hosts/common/default.nix`)**:
  - Explicit CA blacklist of `"Comodo AAA Services root"` following `CVE-2026-111943` (eMudhra incident).
- **Disk Encryption & Permissions**:
  - Full-disk LUKS (`encrypted_disk`) on the portable machine (`macbook-t2`).
  - Restricted `/boot` permissions (`fmask=0077`, `dmask=0077`) on `desktop`.
- **AI Sandboxing (`home/clement/common/ai/opencode.nix`)**:
  - `opencode` is always wrapped inside **`nono`** (Linux Landlock + namespace isolation: `network`, `loopback`, `ipc`, `uts`, `mounts`, `af_unix_mediation = "pathname"`), launched with `--rollback`.
  - **Default-deny network egress** (`allow_domain = [ "proxy-deny-all.invalid" ]`): only the self-hosted homelab LiteLLM proxy (`https://litellm.<homelab_local_domain>`) is reachable.
  - **Transparent credential injection**: `nono` injects the `Authorization: Bearer ...` header from `/run/secrets/litellm_api_key`; the AI process never reads the actual API key.
  - Write access is restricted to the current project working directory (`workdir = readwrite`) and OpenCode XDG directories.
  - `~/.config/opencode/AGENTS.md` is declaratively generated to instruct agents not to attempt workarounds or draft profiles outside NixOS.
- **Networking & Firewall**:
  - Home Wi-Fi uses **WPA3-Personal** (`key-mgmt = "sae"`).
  - NixOS firewall is enabled with minimal, explicit openings: KDE Connect (`1714-1764` TCP/UDP) and Steam (Remote Play / Dedicated Server).
- **Virtualization & USB (`hosts/common/optional/virtualization.nix`)**:
  - **Podman** (with `dockerCompat = true`, inter-container DNS, and weekly `autoPrune`) instead of the privileged Docker daemon.
  - KVM / `libvirtd` + `virt-manager` + `qemu`.
  - Broad USB redirection is disabled (`spiceUSBRedirection` intentionally commented out) in favor of an **explicit `udev` whitelist** (only the Alfa ACH USB Wi-Fi adapter `0bda:8812`, group `kvm`, mode `0660`).
- **Passwords & VPN**:
  - **Proton** ecosystem: `proton-pass` (Firefox's built-in password manager is disabled via `signon.rememberSignons = false`) and `proton-vpn`.

---

## 3. Privacy

Minimizing telemetry, tracking, and metadata leakage is a core design priority:

- **Hardened Firefox (`home/clement/common/firefox.nix`)**:
  - **Search engine**: DuckDuckGo (`ddg`) as default for both regular and private browsing, Google secondary, Bing hidden.
  - **Zero telemetry**: full opt-out of telemetry pings, Shield/studies, HealthReport, Activity Stream telemetry, and Firefox Accounts (`identity.fxaccounts.enabled = false`).
  - **Active protection**: `privacy.trackingprotection.enabled = true`, `dom.security.https_only_mode = true`.
  - **Clean new tab page**: top sites, sponsored tiles, and search shortcuts disabled; default shortcuts explicitly blocked (YouTube, Facebook, Wikipedia, Reddit, Amazon, Twitter).
  - **Strict declarative extension permissions**: `ublock-origin`, `proton-pass`, and `sponsorblock` installed via Nix with `exactPermissions = true`, `exhaustivePermissions = true`, and `force = true` (no silent permission creep).
  - **Homelab integration**: direct `.lan` domain resolution (`browser.fixup.domainsuffixwhitelist.lan = true`).
- **Spoofed / Static Geolocation (`hosts/common/locale.nix`)**:
  - `geoclue2` is pinned to a **static** location in Paris (`48.88888, 2.22222`, altitude `69`, accuracy `1`), with no IP/Wi-Fi geolocation (`tzupdate` disabled).
- **Network Privacy**:
  - IPv6 uses `addr-gen-mode = "stable-privacy"` (RFC 7217, avoids leaking the MAC address).
- **Self-Hosted / Private Comms & AI**:
  - Encrypted/decentralized messaging via **Element Desktop** (Matrix).
  - **OpenCode** configured with `autoshare = false`, `autoupdate = false`, routed exclusively through a self-hosted **LiteLLM** proxy (`litellm/auto-router`, context intentionally capped at 200k to trigger compaction early).
- **No Background Update Checks**:
  - Updates are handled solely by Nix: disabled in `kitty` (`update_check_interval = 0`), `neovim`/`lazy.nvim` (`checker.enabled = false`), and `opencode` (`autoupdate = false`).

---

## 4. User Preferences & Daily Workflow

### Locale, Formatting & Input
- **Locale** (`hosts/common/locale.nix`): English UI (`en_US.UTF-8`) with French regional formatting (`fr_FR.UTF-8` for time, currency, paper, measurement, numbers, telephone).
- **Keyboard** (`hosts/common/keymap.nix`, `hosts/macbook-t2/t2-touchbar.nix`):
  - `keyd` remaps `CapsLock` to `Escape` (tap) and `Control` (hold) globally.
  - **Intentional MacBook T2 exception**: `services.keyd.enable = lib.mkForce false;` is required on `macbook-t2` because enabling `keyd` breaks the `Fn` key interaction with the Touch Bar.
  - US keyboard layout in Mango (`xkb_rules_layout=us`).
- **Trackpad**: natural scrolling, tap-to-click, clickfinger (`trackpad_click_method=2`), 3- and 4-finger gestures configured in Mango.
- **Fonts** (`hosts/common/default.nix`): `FiraCode Nerd Font` + `Noto Color Emoji`.

### Desktop Environments (`hosts/common/optional/desktop-environment/`)
A curated GNOME setup coexists with a Wayland tiling compositor currently under evaluation:
- **GNOME** (via **GDM**):
  - Debloated (`gnome-initial-setup`, `core-apps`, `core-developer-tools`, `games`, `gnome-tour`, `gnome-user-docs` disabled).
  - Hand-picked modern GNOME apps (`nautilus` + `sushi`, `loupe`, `papers`, `decibels`, `showtime`, `simple-scan`, `baobab`, `snapshot`, `gnome-disks`, `seahorse`, `gnome-software` + `flatpak`).
  - Declarative GNOME extensions: `gsconnect` (with `disable-extension-version-validation = true`) and `pip-on-top` (`stick = true` across workspaces). `always-show-log-out = true`.
- **Mango WM** (Wayland/wlroots) — two side-by-side GDM sessions (`systemd` autostart disabled on both shells while testing side by side):
  - `Mango (Noctalia)`: generated config sourcing upstream defaults + `/etc/mango/common.conf` + `~/.config/mango/noctalia.conf` + optional mutable `~/.config/mango/local.conf` scratchpad. Launcher on `Alt+Space`, `ghostty` on `Alt/Super+Return`.
  - `Mango (Dux)`: reads `~/.config/mango/config.conf` natively.
  - Shared overrides (`/etc/mango/common.conf`): `eDP-1` scaling at `1.333333`, trackpad settings, tag `9` dedicated to Steam (tile layout, floating `400x750` Friends List, fullscreen `steam_app_*` games).

### Shell, Terminals & CLI Tools
- **Shell** (`home/clement/common/zsh.nix`): Zsh stored under `$XDG_CONFIG_HOME/zsh`, completion + autosuggestions + syntax highlighting, 100,000-line shared extended history (`ignoreSpace`, `ignoreDups`).
- **CLI Tools**: `starship` (`truncate_to_repo = false`), `zoxide` (replaces `cd`), `fzf`, `pay-respects`, `nh`, `rclone`, `git`.
- **Terminals** (`home/clement/common/terminal.nix`):
  - **Ghostty**: default terminal in Mango (Noctalia & Dux), using upstream/shell-managed defaults (custom settings block commented out).
  - **Kitty**: `FiraCode Nerd Font` size 11, opaque background (`background_opacity = "1"`), padding 10, audio bell disabled, 10,000-line scrollback, `kitty-themes` installed.

### Editor: Neovim (`home/clement/common/neovim/`)
- **Default editor** (`defaultEditor = true`, `vi` and `vim` aliases), Ruby and Python3 providers disabled.
- **Nix-managed LazyVim**:
  - Plugins sourced from `pkgs.vimPlugins` via a `linkFarm` (`dev.path`), with `fallback = true`.
  - **`mason.nvim` disabled**: LSPs and tools come from `extraPackages` (`nixd`, `nixfmt`, `statix`, `lua-language-server`, `stylua`, `ripgrep`, `fd`, `fzf`, `lazygit`, `tree-sitter`).
  - Pre-packaged Treesitter grammars: `lua` and `nix`.
  - `lua/` directory linked via `mkOutOfStoreSymlink` to `~/NixConfig/home/clement/common/neovim/lua` for live edits without rebuilding.
- **Theming & UX**:
  - Static, readable colorschemes are preferred: `tokyonight-night` (default) and `dracula` (Catppuccin explicitly disabled). Dynamic theming via `matugen` / Noctalia Neovim integration (including the LazyVim integration) was tested and intentionally dropped because syntax highlighting became hard to read.
  - `mini.misc` (`setup_termbg_sync()`) syncs the terminal background color with Neovim.
  - `snacks.nvim` (animations disabled, image preview enabled, auto-open explorer on project switch, automatic cleanup of auxiliary windows via `QuitPre` / `<leader>bD`).
  - Relative line numbers, `scrolloff = 7`, `cursorline`, `<C-h/j/k/l>` window navigation.

### Browser, Media, Peripherals & Gaming
- **Firefox UX**: default browser (`xdg.mimeApps`), session restore on startup, native vertical tabs (`sidebar.verticalTabs = true`), minimal declarative toolbar layout.
- **Audio / Peripherals**: **PipeWire** (`rtkit`, 32-bit ALSA, PulseAudio compat), **CUPS** printing, **SANE** scanning + `simple-scan`, phone integration via **KDE Connect / GSConnect**.
- **Media**: `vlc`.
- **Gaming** (`hosts/common/optional/steam.nix`, `home/clement/common/default.nix`): Steam + `proton-ge-bin`, `gamemode` (softrealtime, `amd_performance_level = "high"`), `gamescope`, `mangohud`, `heroic`, `protontricks`, `prismlauncher`.

---

## 5. Known Caveats & Minor Technical Debt

1. **Misleading comment in `hosts/common/keymap.nix`**: line 1 says `# remap tab to esc`, whereas the config actually remaps `capslock`.
2. **AMD-specific `gamemode` settings in shared module**: `hosts/common/optional/steam.nix` sets `amd_performance_level = "high"`, even though it is also imported by `macbook-t2`.
3. **Unset timezone**: in `hosts/common/locale.nix`, both `time.timeZone` and `services.tzupdate.enable` are commented out.
4. **Dead code in `autocmds.lua`**: lines 63-66 in `home/clement/common/neovim/lua/config/autocmds.lua` are unreachable because line 60 already returns on the same condition.
5. **Typo in `t2-network-notification-fix.nix`** (currently commented out): `"unmannaged"` instead of `unmanaged-devices`.
6. **Minor duplications**: `allowUnfree`, `experimental-features`, and `simple-scan` are declared in multiple modules; `programs.gnome-shell` is enabled inside `firefox.nix` and `kdeconnect.nix` (GNOME-coupled even when using Mango WM).

---

## 6. Rules & Conventions for Agents Working on This Repo

1. **Language & Naming**:
   - **Every comment, variable name, attribute name, and identifier must be written in English.**
2. **Preserve Modularity**:
   - Shared across all hosts → `hosts/common/`
   - Opt-in features → `hosts/common/optional/`
   - Host-specific config → `hosts/<hostname>/`
   - User-level config → `home/clement/common/`
3. **Security & Secrets**:
   - **Never** commit plaintext secrets (API keys, passwords, SSID/PSK, homelab domain) or expose them to `/nix/store`. Use `sops-nix` (`sops.templates` or out-of-store generation with `umask 077`).
   - **Never** bypass the `nono` sandbox or draft profiles in `profile-drafts` / suggest `nono profile promote`; all OpenCode sandbox changes must be declared in `home/clement/common/ai/opencode.nix`.
4. **Hardware Constraints**:
   - Do **not** re-enable `services.keyd` on `macbook-t2` (`hosts/macbook-t2/t2-touchbar.nix`), as it breaks the `Fn` key with the Touch Bar.
   - Do **not** break `substituter.nix` / the `my-t2-kernel` Cachix cache on `macbook-t2`, to avoid local Linux T2 kernel compilation.
5. **Pure Declarative Approach**:
   - Avoid imperative package/tool managers (no `mason.nvim`, no in-app auto-updaters).
   - For any new Firefox extension, explicitly declare its permissions (`exactPermissions` + `exhaustivePermissions`).
   - Keep readable static colorschemes in Neovim rather than auto-generated `matugen` palettes.
6. **Formatting & Tooling**:
   - Format Nix with `nixfmt` (check with `statix` / `nixd`) and Lua with `stylua`.
   - Use `nh os switch` (targeting `~/NixConfig`) to apply system changes.
