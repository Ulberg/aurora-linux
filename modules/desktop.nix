# Hyprland and what goes with it. Settings live in config/hypr.
{ pkgs, ... }:
{
  time.timeZone = "Europe/Oslo";

  programs.hyprland.enable = true;
  systemd.packages = [ pkgs.hyprpolkitagent ];

  fonts.packages = [
    pkgs.nerd-fonts.monaspace
    pkgs.nerd-fonts.jetbrains-mono
  ];

  environment.systemPackages = with pkgs; [
    vicinae          # launcher + clipboard history (Raycast)
    wl-kbptr         # click anything from the keyboard (Shortcat)
    waybar mako hyprpolkitagent swaybg
    brightnessctl grim slurp wl-clipboard
  ];
}
