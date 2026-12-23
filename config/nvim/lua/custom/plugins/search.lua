-- Searching and moving between files: <Space>f...
local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  gh 'nvim-telescope/telescope-file-browser.nvim',
  gh 'jvgrootveld/telescope-zoxide',
}

require('telescope').setup {
  defaults = {
    path_display = function(_, path)
      local tail = require('telescope.utils').path_tail(path)
      local parts = vim.split(path, '/')
      local n = #parts
      if n > 2 then
        return table.concat({ parts[n - 2], parts[n - 1], tail }, '/')
      end
      return path
    end,
  },
  extensions = {
    ['ui-select'] = { require('telescope.themes').get_dropdown() },
    file_browser = { hijack_netrw = true },
    zoxide = {
      mappings = {
        default = {
          after_action = function() require('telescope.builtin').find_files() end,
        },
      },
    },
  },
}
require('telescope').load_extension 'file_browser'
require('telescope').load_extension 'zoxide'

require('which-key').add { { '<leader>f', group = '[F]ind' } }

local builtin = require 'telescope.builtin'
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = '[F]ind [H]elp' })
vim.keymap.set('n', '<leader>fk', builtin.keymaps, { desc = '[F]ind [K]eymaps' })
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = '[F]ind [F]iles' })
vim.keymap.set('n', '<leader>fs', builtin.builtin, { desc = '[F]ind [S]elect Telescope' })
vim.keymap.set('n', '<leader>fw', builtin.grep_string, { desc = '[F]ind current [W]ord' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = '[F]ind by [G]rep' })
vim.keymap.set('n', '<leader>fd', builtin.diagnostics, { desc = '[F]ind [D]iagnostics' })
vim.keymap.set('n', '<leader>fr', builtin.resume, { desc = '[F]ind [R]esume' })
vim.keymap.set('n', '<leader>ft', builtin.tags, { desc = '[F]ind [T]ags' })
vim.keymap.set('n', '<leader>f.', builtin.oldfiles, { desc = '[F]ind Recently Opened Files' })
vim.keymap.set('n', '<leader>fa', function()
  builtin.git_files { show_untracked = true, hidden = true }
end, { desc = '[F]ind [A]ll git files' })
vim.keymap.set('n', '<leader>fn', function()
  builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true }
end, { desc = '[F]ind [N]eovim files' })
vim.keymap.set('n', '<leader>T', ':Telescope<CR>', { noremap = true, desc = 'Open Telescope' })
vim.keymap.set('n', '<leader>z', function()
  require('telescope').extensions.zoxide.list()
end, { desc = '[Z]oxide' })
vim.keymap.set('n', '<leader>fb', function()
  require('telescope').extensions.file_browser.file_browser {
    hidden = true,
    path = '%:p:h',
    select_buffer = true,
  }
end, { desc = 'File [B]rowser' })
