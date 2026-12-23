# Keys

| Keys | Action |
|---|---|
| Cmd+Space | Launcher (Vicinae) |
| Cmd+R | This list |
| Cmd+Option+G F O S T X E | Ghostty, Firefox, Obsidian, Slack, Tidal, 1Password, Files |
| Cmd+Return | New terminal window |
| Cmd+Tab | Previous window |
| Cmd+H J K L | Focus window left, down, up, right |
| Cmd+Shift+H J K L | Move window |
| Cmd+Ctrl+H J K L | Resize window |
| Cmd+1-9 / Cmd+Shift+1-9 | Go to workspace / send window there |
| Cmd+Shift+F / Cmd+M | Fullscreen / fill but keep the bar |
| Cmd+D / Cmd+Shift+D | Pop-up workspace / send window there |
| Cmd+Q | Close window |
| Cmd+C X V A Z S W F T | Copy, cut, paste, select all, undo, save, close tab, find, new tab |
| Cmd+Shift+V | Clipboard history |
| Cmd+P | Click anything: type the letters shown |
| Cmd+Shift+P | Click by grid, if Cmd+P misses something |
| Cmd+Shift+S | Screenshot an area to the clipboard |
| Cmd+Backspace | Delete the line (terminal) |
| Cmd+Ctrl+Q | Lock (closing the lid also locks) |
| Cmd+Shift+E | Log out |
| Caps Lock | Escape |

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
