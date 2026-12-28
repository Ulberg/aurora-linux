# aurora-linux

My computers, as code: a MacBook Neo and an M4 Mac mini. NixOS on Apple Silicon (Aurora), Hyprland, Home Manager.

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
| Let Claude Code work on a project, walled off | `dev` in the project folder (see below) |

## How updates stay safe

- Every version is an exact commit in `flake.nix`, `flake.lock` and `config/nvim/nvim-pack-lock.json`.
- `update` only takes commits that have been public for 30 days, and only forward.
  A new commit with a faked old date is refused, and so is rewritten history.
- NixOS, all apps and the kernel come through Aurora, so they wait together.
- Waiting also delays security fixes. For a serious one, use `update --now aurora`.
- Not covered: Firefox extensions update themselves, and web apps (Slack, Tidal) are
  whatever their website serves.

## dev: Claude Code in a sandbox

Run `dev` in a Git project to start Claude Code in a Podman container, or `dev --shell` for a shell.
The container sees only that folder, with its `.git` read-only, so nothing in it can plant a Git hook.
It has no home folder, SSH keys, 1Password or other sockets, and none of my environment.
It reaches only the sites in `config/dev/proxy.yaml`, through iron-proxy; everything else gets no connection.
npm and pnpm refuse package versions younger than 30 days.

- On exit, `dev` lists anything new that could run on the Mac later: changed `package.json` scripts,
  `.envrc`, nested `.git` folders, links out of the project. Read the diff before running anything.
- Claude's sign-in is shared by all projects and lives inside the container, so code in it could use it.
- The allowed sites can still be used to send the project out.
- Everything `dev` keeps is in `~/.dev` (images, sign-in, proxy certificate, logs). Delete it to start over.
- The image is built from the pinned nixpkgs by `rebuild` (`config/dev/image.nix`), so `update` covers it.

## Where things are

    flake.nix      versions, and which computers exist
    hosts/<name>/  only what is different on that Mac: neo, mini. machine.nix has its disk IDs,
                   config/ its changes to the app settings (~/.config/host).
    modules/       the base every Mac imports (default.nix): desktop, lock screen, apps, terminal
    home/          Home Manager: links config/ into place, Git settings
    config/        the settings files themselves, shared
    bin/           update, rebuild and dev

## Setting up again from nothing

1. In macOS, install Aurora with NixOS and GNOME, user name `endreulberg`.
2. Sign in to GitHub and get the repo:
   `nix-shell -p git gh --run "gh auth login && gh repo clone aurora-linux ~/aurora-linux"`
3. `AURORA_HOST=neo bash ~/aurora-linux/bootstrap.sh` (or `mini`), then restart and choose Hyprland at the login screen.
4. By hand: sign in to 1Password and turn on its SSH agent, enrol a fingerprint (Neo), sign in to Firefox, Slack and Tidal.

A new install gets new disk IDs. `bootstrap.sh` copies them in, so commit `hosts/<name>/machine.nix` after.
For another Mac, add `hosts/<name>/default.nix` that imports `../../modules` and holds only what is different there, and add its line under `hosts` in `flake.nix`.
The Mac is then called `<name>`, which is how `rebuild` knows which one it is on. For the Mini, see `plan.md`.
