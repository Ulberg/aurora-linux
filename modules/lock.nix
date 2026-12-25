# Lock screen, login screen, lid and Touch ID.
# Touch ID for sudo and 1Password prompts is already on in Aurora; hyprlock talks
# to the same reader (see config/hypr/hyprlock.conf). The first login after a
# restart always asks for the password, as on macOS; after that the login
# screen also takes a fingerprint.
{ lib, pkgs, user, ... }:
{
  programs.hyprlock.enable = true;

  # Fingerprint at the login screen too, e.g. after logging out (Cmd+Shift+Q twice).
  # Aurora patches the GNOME login screen at startup; nothing is compiled.
  # A fingerprint login does not unlock the GNOME keyring, where gh keeps its
  # GitHub token: the first gh command after such a login asks for the password.
  aurora.sep.greeterFingerprint.enable = true;

  # Account picture on the login screen (and for apps that read ~/.face).
  systemd.tmpfiles.rules = [
    "L+ /var/lib/AccountsService/icons/${user} - - - - ${../config/profile.png}"
  ];

  # hyprland.lua starts hypridle, because a plain Hyprland session does not
  # start systemd's graphical session. Without this it would be set up twice.
  services.hypridle.enable = lib.mkForce false;
  environment.systemPackages = [ pkgs.hypridle ];

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend"; # hypridle locks first, then lets it sleep
    HandleLidSwitchExternalPower = "suspend";
  };
}
