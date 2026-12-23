-- Moving inside a file, copying and pasting
local opts = { noremap = true, silent = true }

vim.keymap.set('n', '<C-d>', '<C-d>zz', vim.tbl_extend('force', opts, { desc = 'Half-page down (centered)' }))
vim.keymap.set('n', '<C-u>', '<C-u>zz', vim.tbl_extend('force', opts, { desc = 'Half-page up (centered)' }))

vim.keymap.set('n', 'j', 'jzz', vim.tbl_extend('force', opts, { desc = 'Down (centered)' }))
vim.keymap.set('n', 'k', 'kzz', vim.tbl_extend('force', opts, { desc = 'Up (centered)' }))
vim.keymap.set('n', 'h', 'hzz', vim.tbl_extend('force', opts, { desc = 'Left (centered)' }))
vim.keymap.set('n', 'l', 'lzz', vim.tbl_extend('force', opts, { desc = 'Right (centered)' }))

vim.keymap.set('n', 'n', 'nzz', vim.tbl_extend('force', opts, { desc = 'Next search result (centered)' }))
vim.keymap.set('n', 'N', 'Nzz', vim.tbl_extend('force', opts, { desc = 'Prev search result (centered)' }))

vim.keymap.set('v', '<', '<gv', opts)
vim.keymap.set('v', '>', '>gv', opts)

for mark = ('a'):byte(), ('z'):byte() do
  local ch = string.char(mark)
  vim.keymap.set('n', "'" .. ch, "'" .. ch .. 'zz', vim.tbl_extend('force', opts, { desc = 'Jump to mark ' .. ch .. ' (centered)' }))
end

vim.api.nvim_set_keymap('i', '<A-h>', '<C-\\><C-o>b', { noremap = true })
vim.api.nvim_set_keymap('i', '<A-l>', '<C-\\><C-o>e<Right>', { noremap = true })

vim.keymap.set({ 'v', 'n' }, '<leader>cp', '"+y', { desc = 'Copy to clipboard' })
vim.keymap.set({ 'v', 'n' }, '<leader>pb', '"+p', { desc = 'Paste from clipboard' })

vim.keymap.set('n', 's', '<Nop>', { noremap = true, silent = true })

-- Option types symbols on this keyboard, so Option+h / Option+l arrive as these.
vim.keymap.set('i', 'ħ', '<C-\\><C-o>b', { desc = 'Back a word' })
vim.keymap.set('i', 'ł', '<C-\\><C-o>e<Right>', { desc = 'Forward a word' })
