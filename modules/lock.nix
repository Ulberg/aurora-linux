# Lock screen and login screen. Lid, sleep and Touch ID differ per Mac: see
# hosts/<name>/hardware.nix.
{ lib, pkgs, user, ... }:
{
  programs.hyprlock.enable = true;

  # Account picture on the login screen (and for apps that read ~/.face).
  systemd.tmpfiles.rules = [
    "L+ /var/lib/AccountsService/icons/${user} - - - - ${../config/profile.png}"
  ];

  # hyprland.lua starts hypridle, because a plain Hyprland session does not
  # start systemd's graphical session. Without this it would be set up twice.
  services.hypridle.enable = lib.mkForce false;
  environment.systemPackages = [ pkgs.hypridle ];
}
