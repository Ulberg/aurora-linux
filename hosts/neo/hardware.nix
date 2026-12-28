# What only the MacBook Neo has: a lid and Touch ID.
{ ... }:
{
  # Touch ID for sudo and 1Password prompts is already on in Aurora; hyprlock talks
  # to the same reader (see config/hyprlock.conf here). The first login after a
  # restart always asks for the password, as on macOS; after that the login
  # screen also takes a fingerprint, e.g. after logging out (Cmd+Shift+Q twice).
  # Aurora patches the GNOME login screen at startup; nothing is compiled.
  # A fingerprint login does not unlock the GNOME keyring, where gh keeps its
  # GitHub token: the first gh command after such a login asks for the password.
  aurora.sep.greeterFingerprint.enable = true;

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend"; # hypridle locks first, then lets it sleep
    HandleLidSwitchExternalPower = "suspend";
  };
}
