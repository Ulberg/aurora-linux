# aurora-linux

My computer, as code: NixOS on Apple Silicon (Aurora), Hyprland, Home Manager.

## Everyday

| I want to | Do this |
|---|---|
| Change a setting for Hyprland, Neovim, Ghostty, zsh | Edit it in `config/`. It applies at once, no rebuild. |
| Add or remove an app | Edit `modules/apps.nix` or `modules/terminal.nix`, then `rebuild` |
| Update everything | `update` |
| See what an update would do | `update --check` |
| Get a security fix today | `update --now aurora` |
| Undo a system change | `sudo nixos-rebuild switch --rollback`, or press Esc at startup and pick an older one |
| See my shortcuts | Cmd+?, or `KEYS.md` |

## How updates stay safe

- Every version is an exact commit in `flake.nix`, `flake.lock` and `config/nvim/nvim-pack-lock.json`.
- `update` only takes commits that have been public for 30 days, and only forward.
  A new commit with a faked old date is refused, and so is rewritten history.
- NixOS, all apps and the kernel come through Aurora, so they wait together.
- Waiting also delays security fixes. For a serious one, use `update --now aurora`.
- Not covered: Firefox extensions update themselves, and web apps (Slack, Tidal) are
  whatever their website serves.

## Where things are

    flake.nix      versions, and which computers exist
    hosts/neo/     only for the MacBook Neo. machine.nix has its disk IDs.
    modules/       system: desktop, lock and Touch ID, apps, terminal
    home/          Home Manager: links config/ into place, Git settings
    config/        the settings files themselves
    bin/           update and rebuild

## Setting up again from nothing

1. In macOS, install Aurora with NixOS and GNOME, user name `endreulberg`.
2. Sign in to GitHub and get the repo:
   `nix-shell -p git gh --run "gh auth login && gh repo clone aurora-linux ~/aurora-linux"`
3. `bash ~/aurora-linux/bootstrap.sh`, then restart and choose Hyprland at the login screen.
4. By hand: sign in to 1Password and turn on its SSH agent, enrol a fingerprint, sign in to Firefox, Slack and Tidal.

A new install gets new disk IDs. `bootstrap.sh` copies them in, so commit `hosts/neo/machine.nix` after.
For another Mac, add `hosts/<name>/` and a line in `flake.nix`, then run `AURORA_HOST=<name> bash bootstrap.sh`.
