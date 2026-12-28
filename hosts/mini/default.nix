# Mac mini (M4, 2024): desktop, and media player on the TV
{ user, ... }:
{
  imports = [
    ./machine.nix # copied in by bootstrap.sh on the Mini: disk IDs. Never edit or share between Macs.
    ./hardware.nix
    ./media.nix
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
