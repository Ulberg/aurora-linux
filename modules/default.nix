# The base every Mac builds on: hosts/<name>/default.nix imports this and adds
# only what is different there. A setting here that one Mac needs otherwise:
# set it in that host with lib.mkForce.
{ user, ... }:
{
  imports = [
    ./desktop.nix
    ./lock.nix
    ./apps.nix
    ./terminal.nix
    ./wallpaper.nix
    ./dev-sandbox.nix
  ];

  nixpkgs.config.allowUnfree = true;

  # The account password unlocks the disk; first-boot setup is finished.
  aurora.firstboot.passwordHooks = false;

  programs._1password-gui.polkitPolicyOwners = [ user ];
}
