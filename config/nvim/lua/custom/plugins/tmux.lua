-- Ctrl+h/j/k/l moves between vim splits and tmux panes
local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add { gh 'christoomey/vim-tmux-navigator' }

vim.keymap.set('n', '<c-h>', '<cmd>TmuxNavigateLeft<cr>', { desc = 'Tmux Navigate Left' })
vim.keymap.set('n', '<c-j>', '<cmd>TmuxNavigateDown<cr>', { desc = 'Tmux Navigate Down' })
vim.keymap.set('n', '<c-k>', '<cmd>TmuxNavigateUp<cr>', { desc = 'Tmux Navigate Up' })
vim.keymap.set('n', '<c-l>', '<cmd>TmuxNavigateRight<cr>', { desc = 'Tmux Navigate Right' })
