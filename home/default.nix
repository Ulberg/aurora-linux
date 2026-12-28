{ config, user, host, ... }:
let
  # Links straight into this repo, so edits apply at once without a rebuild.
  repo = "${config.home.homeDirectory}/aurora-linux";
  linkRepo = path: config.lib.file.mkOutOfStoreSymlink "${repo}/${path}";
  link = path: linkRepo "config/${path}";
in
{
  imports = [ ./git.nix ./theme.nix ];

  home = {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = "26.05"; # leave as is
    file = {
      ".zshrc".source = link "zsh/zshrc";
      ".p10k.zsh".source = link "zsh/p10k.zsh";
      ".face".source = link "profile.png"; # account picture, same as the login screen
    };
  };

  xdg.configFile = {
    # This Mac's own settings. The files in config/ load theirs from here.
    "host".source = linkRepo "hosts/${host}/config";
    "hypr".source = link "hypr";
    "nvim".source = link "nvim";
    "ghostty".source = link "ghostty";
    "bat".source = link "bat";
    "xkb".source = link "xkb";
    "waybar".source = link "waybar";
    "swayosd".source = link "swayosd";
  };

  # Text and code files open in Neovim inside Ghostty, from Files, Firefox or xdg-open.
  xdg.desktopEntries.nvim-ghostty = {
    name = "Neovim";
    genericName = "Text Editor";
    exec = "ghostty -e nvim %F";
    icon = "nvim";
    terminal = false;
    mimeType = [ "text/plain" "text/markdown" "text/x-shellscript" "text/x-python" "text/x-csrc"
      "text/x-chdr" "text/x-lua" "text/x-nix" "application/json" "application/x-yaml"
      "application/toml" "text/csv" "application/x-shellscript" ];
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      let nvim = "nvim-ghostty.desktop"; in {
        "text/plain" = nvim; "text/markdown" = nvim; "text/x-shellscript" = nvim;
        "application/x-shellscript" = nvim; "text/x-python" = nvim; "text/x-csrc" = nvim;
        "text/x-chdr" = nvim; "text/x-lua" = nvim; "text/x-nix" = nvim; "application/json" = nvim;
        "application/x-yaml" = nvim; "application/toml" = nvim; "text/csv" = nvim;
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop"; # kept from before
      };
  };

  # Home Manager and nixpkgs age separately before `update` takes them.
  home.enableNixpkgsReleaseCheck = false;
  manual.manpages.enable = false;
}
