# What is different on the Mac mini: no lid, battery or Touch ID, and no sleep.
{ ... }:
{
  # Sleep is broken on this Mac: it can restart, or never wake.
  # github.com/aurora-silicon/linux issues 6674 and 6679. Remove when fixed.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };
  services.displayManager.gdm.autoSuspend = false; # nor at the login screen
}
