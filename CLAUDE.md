# For Claude Code

NixOS through Aurora on a MacBook Neo (A18 Pro, 8 GB) and an M4 Mac mini, both aarch64-linux. Read README.md and KEYS.md first.

- Apply with `rebuild`. Versions only change through `update`; never edit commits or run `nix flake update`.
- Shared files never check which Mac they run on. What differs goes in `hosts/<name>/`; every Mac has the same files in `config/` there.
- Never edit `hosts/*/machine.nix` or `/etc/nixos`.
- Do not declare `users.users.endreulberg` or change its password or groups: that password also unlocks the disk.
- Do not override Mesa, the kernel or nixpkgs. Aurora supplies them.
- The Neo has 8 GB of RAM: avoid anything that has to be compiled. `rebuild` warns about it.
- Hyprland 0.57 uses Lua. Option is `MOD5`, not `ALT`. Check with `Hyprland --verify-config`.
- Everything must be reachable from the keyboard. Keep KEYS.md in step with the shortcuts.
- Never commit secrets. SSH keys live in 1Password.
