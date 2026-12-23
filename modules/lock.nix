# Lock screen, lid and Touch ID.
# Touch ID for sudo and 1Password prompts is already on in Aurora; hyprlock talks
# to the same reader (see config/hypr/hyprlock.conf). The login screen after a
# restart always asks for the password.
{ lib, pkgs, ... }:
{
  programs.hyprlock.enable = true;

  # hyprland.lua starts hypridle, because a plain Hyprland session does not
  # start systemd's graphical session. Without this it would be set up twice.
  services.hypridle.enable = lib.mkForce false;
  environment.systemPackages = [ pkgs.hypridle ];

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend"; # hypridle locks first, then lets it sleep
    HandleLidSwitchExternalPower = "suspend";
  };
}
