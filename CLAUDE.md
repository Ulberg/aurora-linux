# For Claude Code

NixOS on a MacBook Neo (A18 Pro, 8 GB, aarch64-linux) through Aurora. Read README.md and KEYS.md first.

- Apply with `rebuild`. Versions only change through `update`; never edit commits or run `nix flake update`.
- Never edit `hosts/neo/machine.nix` or `/etc/nixos`.
- Do not declare `users.users.endreulberg` or change its password or groups: that password also unlocks the disk.
- Do not override Mesa, the kernel or nixpkgs. Aurora supplies them.
- 8 GB of RAM: avoid anything that has to be compiled. `rebuild` warns about it.
- Hyprland 0.57 uses Lua. Option is `MOD5`, not `ALT`. Check with `Hyprland --verify-config`.
- Everything must be reachable from the keyboard. Keep KEYS.md in step with the shortcuts.
- Never commit secrets. SSH keys live in 1Password.
