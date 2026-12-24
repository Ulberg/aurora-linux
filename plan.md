# Plan: one repo, several Macs

Goal: the MacBook Neo and an M4 Mac mini run the same setup from this repo.
Everything shared lives in shared files with no "which machine is this?"
checks. Everything machine-specific lives in that machine's folder under
`hosts/`, and is picked up by name.

## 1. Layout

```
modules/            shared system settings only: apps, terminal, desktop, wallpaper, locking
config/             shared app settings only: Hyprland, Waybar, hyprlock, Ghostty, zsh, nvim
hosts/
  neo/
    default.nix     imports the shared modules + the Neo's own pieces
    machine.nix     disk IDs, written by the installer (never edit)
    hardware.nix    lid, battery, fingerprint at the login screen
    config/         the Neo's overrides for the shared app settings
      hypr.lua        built-in keyboard (nomac) and trackpad
      hyprlock.conf   the fingerprint prompt
      waybar.jsonc    right side of the bar, battery included
      ghostty         (empty unless the Neo needs something)
      zshrc           (empty unless the Neo needs something)
  mini/
    default.nix, machine.nix, hardware.nix
    config/         the same file names, the Mini's version (or empty)
```

## 2. How the overrides are loaded

- **System (Nix):** the flake builds each Mac from `./hosts/<name>`, and that
  host's `default.nix` imports the shared modules plus its own files. This
  already works today.
- **App settings:** Home Manager links `~/.config/host` to
  `hosts/<this machine>/config/`. Each shared file includes one fixed path:

  | App | Line in the shared file |
  |---|---|
  | Hyprland | `dofile(os.getenv("HOME") .. "/.config/host/hypr.lua")` |
  | hyprlock | `source = ~/.config/host/hyprlock.conf` |
  | Waybar | `"include": ["~/.config/host/waybar.jsonc"]` |
  | Ghostty | `config-file = ?~/.config/host/ghostty` (`?` = skip if missing) |
  | zsh | `[ -f ~/.config/host/zshrc ] && source ~/.config/host/zshrc` |

- **Which machine:** each Mac gets its own hostname (`neo`, `mini`), set in
  its `hosts/<name>/default.nix`. Home Manager gets one setup per machine
  (`endreulberg@neo`, `endreulberg@mini`) so it knows which folder to link.
  `bin/rebuild` and `bin/update` take the host from the hostname instead of
  assuming `neo`; `AURORA_HOST` still overrides it.

Rule: shared files never branch on the machine. They always include the same
override path, and every host supplies every override file, even if empty.

## 3. Steps for the Neo (no visible change)

1. Move out of the shared files into `hosts/neo/`:
   - `modules/lock.nix`: lid handling and `aurora.sep.greeterFingerprint` go
     to `hosts/neo/hardware.nix`. The lock screen itself stays shared.
   - `config/hypr/hyprland.lua`: the `input` block (nomac layout, trackpad
     sensitivity) goes to `hosts/neo/config/hypr.lua`.
   - `config/hypr/hyprlock.conf`: the `auth { fingerprint … }` block and the
     fingerprint label go to `hosts/neo/config/hyprlock.conf`.
   - `config/waybar/config.jsonc`: `modules-right` and the battery module go
     to `hosts/neo/config/waybar.jsonc`.
2. Add the include lines from section 2 to the shared files.
3. Set `networking.hostName = "neo"`.
4. Split `homeConfigurations` per host; link `~/.config/host`.
5. Make `rebuild` and `update` read the hostname.
6. Build-check, `rebuild`, check the Neo is unchanged (bar, lock screen,
   fingerprint, keyboard), commit.

## 4. Adding the M4 Mac mini

1. Install Aurora (GNOME) on the Mini, user `endreulberg`.
2. Clone the repo to `~/aurora-linux`, then `AURORA_HOST=mini bash bootstrap.sh`.
   It copies the Mini's disk IDs into `hosts/mini/machine.nix`.
3. Fill in `hosts/mini/`:
   - `hardware.nix`: no lid, no battery, no fingerprint (Touch ID on a Magic
     Keyboard has no Linux driver yet).
   - `config/hypr.lua`: the keyboard in use. An Apple Norwegian keyboard can
     keep `nomac`; a PC keyboard needs `no`. Hyprland can set a layout per
     keyboard. Monitor scale for the TV or monitor.
   - `config/hyprlock.conf`: password only.
   - `config/waybar.jsonc`: right side without battery.
4. Add `nixosConfigurations.mini = mkHost "mini";` to `flake.nix`.
5. `rebuild` on the Mini, commit `hosts/mini/machine.nix`.

### What to expect from the hardware

From Aurora's hardware validation board (Dec 2026). The board marks the
Mac mini M4 results as recorded on an older kernel and not yet re-checked:

| Works | Partial or failing |
|---|---|
| Graphics, Wi-Fi, Bluetooth, Ethernet | HDMI: works, plugging in while running untested |
| USB-C / Thunderbolt displays, two monitors | More than two monitors unverified |
| Speakers, HDMI and DisplayPort audio | Headphone jack: playback untested |
| USB-C and Thunderbolt devices | Sleep: s2idle fails, deep sleep unreliable |
| | Touch ID on a Magic Keyboard: no driver |

The Mac mini **M4 Pro** has no validated features yet, not even booting.
A media station that stays on (no sleep) avoids the worst gap.

## 5. Media station on the Mini (Stremio)

The Stremio desktop app has no ARM Linux build. Stremio's web app plus its
streaming server does the same job, and both run on ARM Linux.

### Option A: on the Mini itself (recommended start)

- `stremio-service` (Stremio's streaming server) is in nixpkgs for ARM Linux.
  Run it as a user service on the Mini.
- Open `https://web.stremio.com` in Firefox; it finds the local streaming
  server at `127.0.0.1:11470`. Add a Hyprland shortcut that opens it as a
  full-screen app window.
- Video decoding: Aurora patches Firefox for hardware H.264/HEVC decoding on
  Apple silicon, served from the Aurora cache (nothing to compile). `mpv
  --hwdec=vaapi` also decodes in hardware, for files played directly.
- HDMI audio to the TV works per the board above.
- Caveat: what the streaming server fetches, and over which network, depends
  on the add-ons in use. Peer-to-peer add-ons expose the Mini's IP address to
  other peers and the legality depends on the content; prefer official or
  licensed sources.

### Option B: a box elsewhere, the Mini only plays

For a remote box that downloads or stores media (a cloud server, or a
machine at home), with the Mini as the player:

- Connect the Mini to the box over **Tailscale** (WireGuard underneath; in
  nixpkgs for ARM). Nothing is exposed to the internet: no open ports, keys
  per device, works through home routers. Better than an SSH tunnel for
  video: no tunnel to keep alive, and it works from any device.
- On the box, run either `stremio-service` (the Mini's web.stremio.com then
  points at the box's streaming server over Tailscale) or a media server
  such as **Jellyfin** for your own files (Jellyfin Media Player or the web
  app on the Mini; both in nixpkgs for ARM).
- SSH stays for administering the box, keys only, also over Tailscale.

### Option C: run the x86 desktop app under emulation

Aurora ships FEX, which runs x86 Linux programs on Apple silicon (it is how
Steam games run). The official Stremio Flatpak could run under it, but it
needs an x86 root filesystem and is slower and less tested than option A.
Only worth it if the web app misses something.

## Order

1. Section 3 (split the Neo), now.
2. Sections 4 and 5A when the Mini is set up.
3. Option B only if playback on the Mini itself falls short.
