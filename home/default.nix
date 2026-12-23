{ config, user, ... }:
let
  # Links straight into this repo, so edits apply at once without a rebuild.
  repo = "${config.home.homeDirectory}/aurora-linux";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/config/${path}";
in
{
  imports = [ ./git.nix ];

  home = {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = "26.05"; # leave as is
    file = {
      ".zshrc".source = link "zsh/zshrc";
      ".p10k.zsh".source = link "zsh/p10k.zsh";
    };
  };

  xdg.configFile = {
    "hypr".source = link "hypr";
    "nvim".source = link "nvim";
    "ghostty".source = link "ghostty";
    "bat".source = link "bat";
    "xkb".source = link "xkb";
  };

  # Home Manager and nixpkgs age separately before `update` takes them.
  home.enableNixpkgsReleaseCheck = false;
  manual.manpages.enable = false;
}
