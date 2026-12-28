# Keys

| Hold | For |
|---|---|
| Cmd+Option | Going somewhere: an app, a window, a workspace |
| Cmd | What it does on macOS |
| Cmd+Ctrl | Changing the desktop: move, resize, fullscreen, lock |
| Ctrl | The terminal, tmux and vim |

## Cmd+Option: go somewhere
| Keys | Goes to |
|---|---|
| G F O S T X E | Ghostty, Firefox, Obsidian, Slack, Tidal, 1Password, Files (starts it if needed) |
| M | Stremio (Mac mini only) |
| H J K L | Window to the left, below, above, right |
| 1-9 | Workspace |
| D | Pop-up workspace |
| Left Right | Previous, next tab |

## Cmd+Ctrl: change the desktop
| Keys | Action |
|---|---|
| H J K L | Move the window (add Shift to resize) |
| 1-9 / D | Send the window to a workspace / the pop-up workspace |
| F / M | Fullscreen / fill the screen but keep the bar |
| Q | Lock (closing the lid on the Neo also locks) |
| V | Clipboard history |
| Space | Emoji |
| W / B / A | Wi-Fi / Bluetooth / sound (q or Esc closes) |

## Cmd: as on macOS
| Keys | Action |
|---|---|
| Cmd+Space | Launcher |
| Cmd+Shift+Space | Click anything: type the letters shown (Cmd+Ctrl+Shift+Space: by grid) |
| Cmd+Tab / Cmd+< | Previous window / next window of the same app |
| Cmd+W / Cmd+Q | Close tab / quit the app |
| Cmd+H / Cmd+M | Hide app / minimize window. Cmd+Option+letter or Cmd+Tab brings it back |
| Cmd+C X V, Cmd+Shift+V | Copy, cut, paste, paste without formatting |
| Cmd+A Z S, Cmd+Shift+Z | Select all, undo, save, redo |
| Cmd+F G | Find, find next |
| Cmd+T N, Cmd+Shift+T | New tab, new window, reopen tab |
| Cmd+L R, Cmd+1-9 | Address bar, reload, go to tab |
| Cmd+plus, minus, 0 | Zoom |
| Cmd+K / Cmd+, | In Ghostty: clear the screen / settings |
| Cmd+Left Right / Up Down | Start, end of line / of page (add Shift to select) |
| Option+Left Right | One word (add Shift to select) |
| Option+Backspace / Cmd+Backspace | Delete word / to the start of the line |
| Cmd+Shift+3 / 4 | Screenshot of the screen / an area, to Pictures/Screenshots (add Ctrl: clipboard) |
| Cmd+Shift+Q twice | Log out |
| Cmd+? | Search the shortcuts (type to filter, Esc closes) |
| Caps Lock | Escape |

Other Cmd letters are passed on as Ctrl plus the letter, which is what most
Linux apps expect. Inside the launcher, use Ctrl+C and Ctrl+V.

## tmux (prefix is Ctrl+Space)
| Keys | Action |
|---|---|
| prefix % / prefix " | Split right / down |
| Ctrl+H J K L | Move between panes |
| prefix [ then v, y | Select and copy to the system clipboard |
| prefix S / prefix R | Save / restore sessions (also automatic) |

## Neovim (Space is the leader)
| Keys | Action |
|---|---|
| Space f f / f a | Find a file / any git file |
| Space f g / f w | Search text in the project / the word under the cursor |
| Space f . / f r | Recent files / repeat the last search |
| Space f b | File browser |
| Space z | Jump to another project folder |
| Space Space | Open files |
| Space / | Search in this file |
| Space 0, then Space 1-4 | Pin a file, jump to a pinned file |
| Space c p / p b | Copy / paste with the system clipboard |
| Ctrl+H J K L | Move between splits and tmux panes |

Based on kickstart.nvim. Edits to its init.lua are marked ENDRE; everything else
is one file per topic in `config/nvim/lua/custom/plugins/`, loaded
automatically. Update plugins with `:lua vim.pack.update()`.

## Firefox (Vimium)
| Keys | Action |
|---|---|
| f / F | Open a link / in a new tab |
| yf / yy | Copy a link / the page address |
| J K / T | Previous, next tab / search tabs |
| v | Select text; y copies it |
