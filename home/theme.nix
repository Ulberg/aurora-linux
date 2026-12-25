# One colour palette for the whole desktop: Tomorrow (light), as a base16
# scheme. Each app's colour file is written from it into ~/.config/theme/,
# and the apps' own configs include that file. bat, delta, btop, fzf and tmux
# use the terminal's 16 colours, so they follow Ghostty without a file.
#
# To change theme: replace the colours below with another base16 scheme
# (any of the ones at github.com/tinted-theming/schemes), then `rebuild`.
{ lib, ... }:
let
  # base16: 00-07 background to foreground, 08-0F accents.
  c = {
    base00 = "ffffff"; # background
    base01 = "e0e0e0"; # lighter background: bars, lines
    base02 = "d6d6d6"; # selection
    base03 = "8e908c"; # comments, dim text
    base04 = "969896"; # dark foreground
    base05 = "4d4d4c"; # text
    base06 = "282a2e"; # dark text
    base07 = "1d1f21"; # darkest
    base08 = "c82829"; # red
    base09 = "f5871f"; # orange
    base0A = "eab700"; # yellow
    base0B = "718c00"; # green
    base0C = "3e999f"; # cyan
    base0D = "4271ae"; # blue
    base0E = "8959a8"; # purple
    base0F = "a3685a"; # brown
  };

  # The terminal's 16 colours. Tomorrow's own terminal theme uses pure black
  # and a light grey for "black" and "white"; base16 has no such entries.
  ansi = with c; [
    "000000" base08 base0B base0A base0D base0E base0C "bfbfbf"
    "000000" base08 base0B base0A base0D base0E base0C base00
  ];

  hex = name: "#${c.${name}}";
in
{
  xdg.configFile = {
    "theme/palette.json".text = builtins.toJSON c; # for anything else that wants it

    "theme/ghostty".text = ''
      background = ${hex "base00"}
      foreground = ${hex "base05"}
      cursor-color = ${hex "base05"}
      cursor-text = ${hex "base00"}
      selection-background = ${hex "base02"}
      selection-foreground = ${hex "base05"}
    '' + lib.concatImapStrings (i: col: "palette = ${toString (i - 1)}=#${col}\n") ansi;

    # Neovim: mini.base16 builds the colour scheme from these.
    "theme/nvim.lua".text = ''
      return {
        background = 'light',
        palette = {
          ${lib.concatStringsSep ",\n      " (lib.mapAttrsToList (k: v: "${k} = '#${v}'") c)}
        },
      }
    '';

    # Waybar and SwayOSD (GTK CSS).
    "theme/colors.css".text = ''
      @define-color bg      ${hex "base00"};
      @define-color line    ${hex "base01"};
      @define-color select  ${hex "base02"};
      @define-color comment ${hex "base03"};
      @define-color fg      ${hex "base05"};
      @define-color red     ${hex "base08"};
      @define-color orange  ${hex "base09"};
      @define-color yellow  ${hex "base0A"};
      @define-color green   ${hex "base0B"};
      @define-color blue    ${hex "base0D"};
    '';

    # hyprlock: variables used by config/hypr/hyprlock.conf.
    "theme/hyprlock.conf".text = ''
      $bg = rgb(${c.base00})
      $select = rgb(${c.base02})
      $comment = rgb(${c.base03})
      $fg = rgb(${c.base05})
      $red = rgb(${c.base08})
      $blue = rgb(${c.base0D})
    '';
  };

  # btop: the terminal's colours, no background of its own.
  programs.btop = {
    enable = true;
    settings = { color_theme = "TTY"; theme_background = false; };
  };
}
