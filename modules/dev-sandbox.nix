# `dev`: Claude Code and a project's tools in a Podman container (see bin/dev).
# Rootless Podman only: no Docker socket, no `docker` command.
{ pkgs, ... }:
let images = import ../config/dev/image.nix { inherit pkgs; };
in
{
  virtualisation.podman = {
    enable = true;
    dockerCompat = false;
    dockerSocket.enable = false;
  };

  # bin/dev loads the images from here, and the proxy settings with them,
  # so they change together with `rebuild`.
  environment.etc = {
    "dev-sandbox/dev-image".source = images.dev;
    "dev-sandbox/proxy-image".source = images.proxy;
    "dev-sandbox/proxy.yaml".source = ../config/dev/proxy.yaml;
  };
}
