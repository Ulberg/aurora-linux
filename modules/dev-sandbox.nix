# `dev`: Claude Code and a project's tools in a Podman container (see bin/dev).
# Rootless Podman only: no Docker socket, no `docker` command.
{ pkgs, lib, ... }:
let images = import ../config/dev/image.nix { inherit pkgs; };
in
{
  virtualisation.podman = {
    enable = true;
    dockerCompat = false;
    dockerSocket.enable = false;
  };
  # No Podman API sockets either (root's and mine): dev runs podman directly,
  # and a socket is one more way to control containers.
  systemd.sockets.podman.wantedBy = lib.mkForce [ ];
  systemd.user.sockets.podman.wantedBy = lib.mkForce [ ];

  # bin/dev loads the images from here, and the proxy settings with them,
  # so they change together with `rebuild`.
  environment.etc = {
    "dev-sandbox/dev-image".source = images.dev;
    "dev-sandbox/proxy-image".source = images.proxy;
    "dev-sandbox/proxy.yaml".source = ../config/dev/proxy.yaml;
  };
}
