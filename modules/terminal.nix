{ pkgs, user, ... }:
let
  ts = pkgs.vimPlugins.nvim-treesitter;
  # Highlighting and indentation in Neovim. Add a language here and rebuild.
  languages = [
    "bash" "c" "c_sharp" "clojure" "cpp" "css" "csv" "diff" "dockerfile"
    "elixir" "erlang" "fsharp" "git_config" "git_rebase" "gitattributes"
    "gitcommit" "gitignore" "gleam" "go" "gomod" "graphql" "haskell" "hcl"
    "html" "http" "ini" "java" "javascript" "jsdoc" "json" "json5" "just"
    "kotlin" "lua" "luadoc" "make" "markdown" "markdown_inline" "nix" "php"
    "prisma" "python" "query" "regex" "ruby" "rust" "scss" "sql" "ssh_config"
    "svelte" "swift" "terraform" "toml" "tsx" "typescript" "vim" "vimdoc"
    "vue" "xml" "yaml" "zsh"
  ];
in
{
  environment.etc."nvim-treesitter".source = pkgs.symlinkJoin {
    name = "nvim-treesitter-languages";
    paths = [ ts ] ++ map (l: ts.grammarPlugins.${l}) languages;
    postBuild = ''
      rm -rf $out/queries
      ln -s ${ts}/runtime/queries $out/queries
    '';
  };

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    ohMyZsh = { enable = true; plugins = [ "git" ]; };
    interactiveShellInit = ''
      source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
      # vi mode resets keys when it starts, so load fzf's Ctrl+R / Ctrl+T after it
      zvm_after_init_commands+=('source <(${pkgs.fzf}/bin/fzf --zsh)')
    '';
    promptInit = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
    '';
  };
  programs.zoxide.enable = true;
  programs.vim.enable = true;
  programs.git.enable = true;
  environment.variables.EDITOR = "nvim";

  environment.systemPackages = with pkgs; [
    ghostty neovim
    fzf ripgrep fd bat eza yazi lazygit gh delta btop jq
    chafa          # show images in the terminal: chafa photo.jpg
    poppler-utils  # PDF previews in yazi
    unzip          # opening .zip files in Neovim and yazi
    tree-sitter    # nvim-treesitter checks for it; parsers still come from the list above
  ];

  # Keep tmux (and what runs in it) alive after logging out: "lingering" keeps
  # the user's systemd manager running. Set through the linger file rather than
  # users.users.<user>.linger, because that account must not be declared here.
  systemd.tmpfiles.rules = [ "f /var/lib/systemd/linger/${user} 0644 root root -" ];

  programs.tmux = {
    enable = true;
    plugins = with pkgs.tmuxPlugins; [
      sensible yank vim-tmux-navigator resurrect
      continuum      # keep last
    ];
    # Everything goes before the plugins: continuum autosaves through
    # status-right, so setting status-right after it loads turns autosave off.
    extraConfigBeforePlugins = ''
      set -g default-shell ${pkgs.zsh}/bin/zsh
      set -g default-terminal "tmux-256color"
      set -sa terminal-overrides ",*:RGB"

      unbind C-b
      set -g prefix C-Space
      bind C-Space send-prefix

      set -g mouse on
      set -g base-index 1
      setw -g pane-base-index 1
      set -g renumber-windows on
      set -g allow-passthrough on
      # Images in yazi inside tmux: it needs to know the real terminal (Ghostty)
      set -ga update-environment TERM
      set -ga update-environment TERM_PROGRAM
      set -s escape-time 0
      set -g history-limit 50000

      # Copy mode: prefix + [ , v to select, y to copy to the system clipboard
      setw -g mode-keys vi
      set -s copy-command "${pkgs.wl-clipboard}/bin/wl-copy"
      bind -T copy-mode-vi v send-keys -X begin-selection
      bind -T copy-mode-vi C-v send-keys -X rectangle-toggle
      bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel

      bind '"' split-window -v -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"

      set -g @resurrect-dir "~/.tmux/resurrect"
      set -g @resurrect-save "S"
      set -g @resurrect-restore "R"
      set -g @continuum-restore "on"
      set -g @continuum-save-interval "2"

      set -g status-position bottom
      set -g pane-border-lines simple
      set -g pane-border-style fg=black,bright
      set -g pane-active-border-style fg=magenta
      setw -g window-status-format " #W "
      setw -g window-status-current-format " #W "
      setw -g window-status-current-style "#{?window_zoomed_flag,fg=yellow,fg=magenta nobold}"
      setw -g window-status-bell-style "fg=red,nobold"
      set -g status-style bg=default,fg=black,bright
      set -g status-left ""
      set -g status-right "#[fg=black,bright]#S"
    '';
  };
}
