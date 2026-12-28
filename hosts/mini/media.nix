# Films on the TV over HDMI.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    stremio-linux-shell # Stremio with its streaming server. Compiled here: part of it is closed source, so there is no ready-made copy.
    mpv                 # video files
    qbittorrent         # torrents outside Stremio
  ];

  # Sound comes from the TV. The highest number wins: Aurora gives the speaker
  # 1000 and headphones 1100. An output chosen by hand still goes first, and
  # when the TV is off the sound moves to the next one.
  services.pipewire.wireplumber.extraConfig."60-hdmi-default"."monitor.alsa.rules" = [{
    matches = [{ "node.name" = "~alsa_output.*"; "api.alsa.card.name" = "~^Apple HDMI.*"; }];
    actions.update-props."priority.session" = 3000;
  }];
}
