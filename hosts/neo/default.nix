# MacBook Neo (A18 Pro, 8 GB): the shared base, plus what only this Mac has.
{
  imports = [
    ./machine.nix # written by Aurora's installer: disk IDs. Never edit or share between Macs.
    ./hardware.nix
    ../../modules
  ];
}
