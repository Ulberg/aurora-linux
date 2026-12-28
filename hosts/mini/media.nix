# Films on the TV over HDMI.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    stremio-linux-shell # Stremio with its streaming server. Compiled here: part of it is closed source, so there is no ready-made copy.
    mpv                 # video files
    qbittorrent         # torrents outside Stremio
  ];
}
