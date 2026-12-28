# MacBook Neo (A18 Pro, 8 GB)
{ user, ... }:
{
  imports = [
    ./machine.nix # written by Aurora's installer: disk IDs. Never edit or share between Macs.
    ./hardware.nix
    ../../modules/desktop.nix
    ../../modules/lock.nix
    ../../modules/apps.nix
    ../../modules/terminal.nix
    ../../modules/wallpaper.nix
    ../../modules/dev-sandbox.nix
  ];

  nixpkgs.config.allowUnfree = true;

  # The account password unlocks the disk; first-boot setup is finished.
  aurora.firstboot.passwordHooks = false;

  programs._1password-gui.polkitPolicyOwners = [ user ];
}
