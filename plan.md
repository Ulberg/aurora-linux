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
    default.nix     imports the base (modules/default.nix) + the Neo's own pieces
    machine.nix     disk IDs, written by the installer (never edit)
    hardware.nix    lid, battery, fingerprint at the login screen
    config/         the Neo's overrides for the shared app settings
      hypr.lua        trackpad
      hyprlock.conf   the fingerprint prompt
      waybar.jsonc    right side of the bar, battery included
  mini/
    default.nix, machine.nix, hardware.nix, media.nix
    config/hypr.lua screen scale, the Stremio shortcut, no lock during films
    config/hyprlock.conf the same scale for the lock screen
```

## 2. How the overrides are loaded

- **System (Nix):** the flake builds each Mac from `./hosts/<name>`, and that
  host's `default.nix` imports the base (`modules/default.nix`) plus its own files.
- **App settings:** Home Manager links `~/.config/host` to
  `hosts/<this machine>/config/`. Each shared file includes one fixed path:

  | App | Line in the shared file |
  |---|---|
  | Hyprland | `dofile(os.getenv("HOME") .. "/.config/host/hypr.lua")` |
  | hyprlock | `source = ~/.config/host/hyprlock.conf` |
  | Waybar | `"include"`: the host's file, then `defaults.jsonc`; the first to set something wins |
  | Ghostty | `config-file = ?~/.config/host/ghostty` (`?` = skip if missing) |
  | zsh | `[ -f ~/.config/host/zshrc ] && source ~/.config/host/zshrc` |

- **Which machine:** each Mac gets its own hostname (`neo`, `mini`). `flake.nix` sets
  it from the folder name. Home Manager gets one setup per machine
  (`endreulberg@neo`, `endreulberg@mini`) so it knows which folder to link.
  `bin/rebuild` takes the host from the hostname, and `bin/update` calls it;
  `AURORA_HOST` overrides it.
- **Apps only one Mac has:** `hypr.lua` returns them, and the shared file gives
  them their Cmd+Option key.

Rule: shared files never branch on the machine. The base holds everything the
Macs have in common, defaults included. A host sets only what is different
there, and leaves out the files it does not need.

## 3. Steps for the Neo (no visible change)

Done in this branch. What is left is on the Neo itself:

1. Run these together. The first line makes the link to the Neo's own settings
   before the shared files start to need it, so the keyboard layout never drops out:

   ```
   ln -sfn ~/aurora-linux/hosts/neo/config ~/.config/host
   cd ~/aurora-linux && git fetch && git switch one-repo-two-macs
   AURORA_HOST=neo bin/rebuild
   ```

   The name is only needed this once. After it the Neo is called `neo`, and
   plain `rebuild` works.
2. Check that nothing changed: bar, lock screen, fingerprint, keyboard, trackpad.

## 4. Adding the M4 Mac mini

Checked 28 December 2026. Support changes daily, so recheck the links at the
end before installing.

**Verdict: it can be done, as a trial next to macOS.** Aurora's test board has
the base M4 mini reaching the desktop on macOS 27.2 firmware, with NixOS also
started on it. Two things are unproven: a fresh NixOS install with the newest
boot loader, and a real Bluetooth keyboard on this Mac. The installer still
labels this model experimental and asks you to accept a warning.

### Keyboard and mouse at each stage

Keyboard: Norwegian Apple keyboard with Touch ID. Mouse: MX Master 3S.

| Stage | Bluetooth | Keyboard on its USB cable |
|---|---|---|
| Aurora's installer (runs in macOS) | Yes | Yes |
| Startup options and Recovery | Yes. If it is not found, press the power button three times, about a second apart, to pair | Yes |
| Boot menu (only to pick an older version) | No | Should work, not confirmed on this Mac |
| Disk password, if the disk is encrypted | No | Should work, not confirmed on this Mac |
| First setup and login screen | Expected: Aurora copies the pairings from macOS | Yes |
| Desktop and lock screen | Expected | Yes |

- Pair both in macOS before installing. Aurora's `btsync` is on by default and
  already in the version this repo uses. Press a key on the keyboard at the
  first start: Linux finishes the pairing when the keyboard connects.
- "Expected" means the software is there and Bluetooth starts on this Mac, but
  Aurora's board has no test with an actual keyboard or mouse.
- **Decided: the Linux disk is encrypted, and the keyboard's cable is plugged in
  at every start** to type the disk password. Plug it straight into the Mac,
  not a dock. Changing this later means reinstalling.
- The account password is also the disk password. Use only the letters a-z and
  digits: the disk prompt has a US layout, so other characters come out
  differently there than at the login screen.
- Do not count on Touch ID on this keyboard. Aurora's board lists it as untested.

### Install

1. `hosts/mini/` is ready in this branch (step 7). It has to be on `main` before
   `bootstrap.sh` runs on the Mini.
2. On the Mini, in macOS, before clearing any files: `~/wiki` and `~/code` are in
   source control, so check each repository in them for work that is not there
   yet. `git status` shows uncommitted changes, `git stash list` stashed ones,
   and `git log --branches --not --remotes` commits that were never pushed.
   `~/ghidra` can go. Then update to macOS 27.2 or later, restart, and pair the
   keyboard and mouse.
3. Keep macOS. **Do not erase it to make room:** Aurora has disabled removing
   it, because it can lock you out of Recovery. Delete large files instead and
   give Linux the rest of the disk.
4. Connect the TV and turn it on before starting the Mac.
5. Run the newest Aurora Installer (4.1 or later). Choose NixOS, GNOME, user
   `endreulberg`, Norwegian keyboard, and leave "Encrypt the Aurora disk" ticked.
   Write down the recovery key when it is shown.
6. At the first login, turn off Automatic Suspend in GNOME's Power settings.
   Then restart with the cable in and type the disk password. Also try, before
   changing anything: Bluetooth keyboard and mouse after a
   restart, picture and sound over HDMI, Wi-Fi or Ethernet, `sudo`.
7. Already in `hosts/mini/`, to adjust once it runs:
   - `hardware.nix`: no lid, battery or fingerprint. Sleep turned off entirely
     (disable the `sleep`, `suspend`, `hibernate` and `hybrid-sleep` targets).
   - `config/hypr.lua`: no lock or dark screen while Stremio or mpv is full
     screen, and Cmd+Option+M for Stremio. The keyboard layout (`nomac`), mouse
     speed (0) come from the shared `config/hypr/hyprland.lua`; set them here
     if the Mini needs others. The screen scale is 3, for the TV. If the
     key left of 1 and the key right of the left Shift are swapped, change
     `hid_apple.iso_layout`.
   - `media.nix`: section 5.
8. Clone the repo to `~/aurora-linux` and run
   `AURORA_HOST=mini bash bootstrap.sh`. Before restarting, open a new
   terminal and check that `sudo` works. Commit `hosts/mini/machine.nix`.
   The Mini has its own Aurora version in `flake.nix` (`aurora-mini`), the
   same commit the installer put there on 28 December. Its `machine.nix` needs
   a setting that the Neo's older version does not have. `update` moves both
   versions, and they can be one again once they are on the same commit. What
   the installer set up stays in the boot menu as a way back.
9. Optional, for the built-in speaker: `sudo aurora-speaker-upgrade`, starting
   at low volume. Sound over HDMI does not need it.

### What to expect from the hardware

From Aurora's board for the base M4 mini. Most results are from 6 to 17
December, on kernels older than the current one.

| Feature | State |
|---|---|
| Graphics, Wi-Fi, Ethernet, storage, USB-C and Thunderbolt | Working |
| Video decoding in hardware: H.264, HEVC, VP9, AV1 | Working |
| Sound over HDMI, stereo and 5.1 | Working |
| Bluetooth | Working with the Apple keyboard and the MX Master 3S, 28 December. Reconnecting after a restart is not confirmed |
| HDMI picture | Works when connected at start. Plugging in later is untested |
| HDMI in 4K | Working: 3840x2160 at 60 Hz on the LG TV, 28 December |
| Sleep | Broken: can restart or never wake. Keep it off |
| Headphone jack | Playback untested |

The 1920x1280 figure in the earlier note appears to be the resolution of the
tester's own screen, not a limit. The board does not call it one. If 4K fails
on the HDMI port, try a USB-C to HDMI adapter: a 4K screen at 120 Hz has worked
through a Thunderbolt dock.

The M4 Pro mini has different faults. Ignore reports about it.

## 5. Media station on the Mini (Stremio and torrents)

Stremio does have a desktop app for ARM Linux now. Version 1.3.1 is in the
nixpkgs this repo already uses, and on Flathub for ARM.

### Start with this (in `hosts/mini/media.nix`)

- `stremio-linux-shell`: the Stremio app with its streaming server. From
  nixpkgs, so `update` and the 30-day wait cover it. Part of it is closed
  source, so expect a local compile of the app itself.
- `mpv` for video files, and `qbittorrent` for torrents outside Stremio.
- Cmd+Option+M opens Stremio, Cmd+Ctrl+F makes it full screen.

Test on the TV: a 4K HEVC film for ten minutes, with sound. Watch processor use
in `btop`; if it is high, Stremio is not using the video hardware. Aurora
supports it, but nobody has recorded a test with Stremio.
Also check that the screen does not lock during a full-screen film (hypridle
locks after five minutes without input).

### If the app falls short

1. `stremio-service` with `https://web.stremio.com` in Firefox. Aurora patches
   Firefox for hardware video decoding.
2. The Flathub version.
3. A separate box running Jellyfin or `stremio-service`, reached over
   Tailscale, with the Mini only playing.

Torrents show the Mini's IP address to others sharing the same file, and
whether a download is legal depends on the content.

## Order

1. Section 3 on the Neo, then merge.
2. Install on the Mini and do the checks in step 6 before running `bootstrap.sh`.
3. Section 5.

**Stop and go back to macOS if** the keyboard on its cable cannot type the disk
password, the Bluetooth keyboard does not work at the login screen, or HDMI has
no picture after a restart with the TV on. In the first case the way forward is
a new install without encryption. macOS is untouched: hold the power button at start and choose it.

## Sources

- Test board for this Mac: https://github.com/aurora-silicon/hardware-validation/blob/main/Boards/j773g.md
- HDMI test: https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j773g/20261217-beta-hdmi.md
- Installer notes: https://github.com/aurora-silicon/aurora-installer/releases/tag/v0.2.0-beta.4 and https://github.com/aurora-silicon/aurora-installer/releases/tag/v0.2.0-beta.4.1
- Bluetooth pairings from macOS: https://github.com/aurora-silicon/aurora-bless/tree/main/aurora-btsync
- Pairing in Recovery: https://www.macrumors.com/how-to/pair-bluetooth-input-devices-macos-recovery/
- Why macOS stays: https://github.com/aurora-silicon/aurora-distributions/blob/main/docs/whole-disk.md
- Stremio for ARM: https://flathub.org/en/apps/com.stremio.Stremio
