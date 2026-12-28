# Mac mini (M4, 2024), desktop and media player on the TV: the shared base, plus
# what only this Mac has.
{
  imports = [
    ./machine.nix # copied in by bootstrap.sh on the Mini: disk IDs. Never edit or share between Macs.
    ./hardware.nix
    ./media.nix
    ../../modules
  ];
}
