# Commits are signed with the SSH key in 1Password, as on the Mac.
{ ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    ignores = [ ".DS_Store" ];
    signing = {
      format = "ssh";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILmNHd2PpmsmeI47CdRI4IAdfHnYTrkHlS3Oek/om4ug";
      signer = "/run/current-system/sw/bin/op-ssh-sign";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "Ulberg";
        email = "mistermickey@duck.com";
      };
      core = {
        editor = "nvim";
        pager = "delta";
      };
      interactive.diffFilter = "delta --color-only";
      delta = { navigate = true; syntax-theme = "base16"; }; # terminal colours, see home/theme.nix
      merge.conflictStyle = "diff3";
      push = {
        default = "current";
        autoSetupRemote = true;
      };
      remote.pushDefault = "origin";
      init.defaultBranch = "main";
    };
    includes = [{ condition = "gitdir:~/Github/Work/"; path = "~/Github/Work/.gitconfig"; }];
  };

  # SSH keys stay in 1Password (Settings > Developer > Use the SSH agent).
  home.file.".ssh/config".text = ''
    Host *
      IdentityAgent ~/.1password/agent.sock
  '';
}
