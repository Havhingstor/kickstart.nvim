-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

local REALISM = {
  NO_FOLLOW = 0,
  FOLLOW = 1,
  AS_TYPED = 2,
}

local function feedKeys(keys, realism, synchronously)
  local termcodes = vim.api.nvim_replace_termcodes(keys, true, false, true)

  local baseMode = 'n'
  if realism and realism ~= REALISM.NO_FOLLOW then
    baseMode = 'm'
    if realism == REALISM.AS_TYPED then
      baseMode = baseMode .. 't'
    end
  end

  vim.api.nvim_feedkeys(termcodes, baseMode .. (synchronously and 'x' or ''), false)
end

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror message' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<C-x>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Close current buffer
vim.keymap.set('n', '<leader>Q', ':bd<CR>', { desc = 'Close current buffer' })

-- TIP: Disable arrow keys in normal mode
vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

vim.keymap.set('n', 'qß', 'q=', { desc = 'Toggle follow mode' })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-S-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-S-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-S-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-S-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<C-S-q>', '<C-w><C-w>', { desc = 'Move focus to the other window' })

-- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

-- Allow the opening '{' to be at other positions than the first column

-- :map [[ ?{<CR>w99[{
-- :map ][ /}<CR>b99]}
-- :map ]] j0[[%/{<CR>
-- :map [] k$][%?}<CR>

vim.keymap.set({ 'n', 'v', 'o' }, '[[', '?{<CR>w99[{', { desc = 'Previous top level {' })
vim.keymap.set({ 'n', 'v', 'o' }, ']]', 'j0?{<CR>w99[{%/{<CR>', { desc = 'Next top level {' })

local mc = "\"yy/\\V<C-r>=escape(@y, '/')<CR><CR>"

vim.keymap.set('n', '<leader>ni', '*``cgn', { desc = 'Replace the current word and search for it' })
vim.keymap.set('n', '<leader>nI', '*``cgN', { desc = 'Replace the current word and search for it in reverse' })
vim.keymap.set('v', '<leader>ni', mc .. '``cgn', { desc = 'Replace the selection and search for it' })
vim.keymap.set('v', '<leader>nI', mc .. '``cgN', { desc = 'Replace the selection and search for it in reverse' })

function SetupCRMacro()
  vim.keymap.set('n', '<Enter>', function()
    vim.keymap.set('n', '<Enter>', '@zn', { desc = 'Replay the macro' })
    feedKeys('qn', REALISM.NO_FOLLOW, true)
    vim.cmd 'let @z=strpart(@z,0,strlen(@z)-1)'
  end, { desc = 'Replay the macro' })
end

vim.keymap.set('n', '<leader>nm', function()
  SetupCRMacro()
  vim.cmd 'normal! *``qz'
end, { desc = 'Start search for the current word and start recording macro' })
vim.keymap.set('n', '<leader>nM', function()
  SetupCRMacro()
  vim.cmd 'normal! #``qz'
end, { desc = 'Start search for the current word in reverse and start recording macro' })
vim.keymap.set('v', '<leader>nm', function()
  SetupCRMacro()
  feedKeys(mc .. 'gvqZ')
  vim.cmd 'let @z="gn"'
end, { desc = 'Start search for the current word and start recording macro' })
vim.keymap.set('v', '<leader>nM', function()
  SetupCRMacro()
  feedKeys(string.gsub(mc, '/', '?', 1) .. 'gvqZ')
  vim.cmd 'let @z="gn"'
end, { desc = 'Start search for the current word and start recording macro' })

function SetupCursor() vim.keymap.set('n', '<Enter>', 'Qn', { desc = 'Add cursor, jump to next' }) end

vim.keymap.set('n', '<C-.>', 'Q*', { desc = 'Add a multicursor at the current position and search for the current word' })
vim.keymap.set('v', '<C-.>', function()
  SetupCursor()
  feedKeys(mc .. '``Qn', nil, true)
end, { desc = 'Add a multicursor at the selection and search for it' })

vim.keymap.set('n', '<C-S-.>', 'Q#', { desc = 'Add a multicursor at the current position and search for the current word in reverse' })
vim.keymap.set('v', '<C-S-.>', function()
  SetupCursor()
  feedKeys(string.gsub(mc, '/', '?', 1) .. '``Qn', nil, true)
end, { desc = 'Add a multicursor at the selection and search for it in reverse' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op { timeout = 200 } end,
})

-- Restore cursor position on file open
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Restore cursor position on file open',
  group = vim.api.nvim_create_augroup('kickstart-restore-cursor', { clear = true }),
  pattern = '*',
  callback = function()
    local line = vim.fn.line '\'"'
    if line > 1 and line <= vim.fn.line '$' then
      vim.cmd 'normal! g\'"'
    end
  end,
})

-- auto-create missing dirs when saving a file
vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Auto-create missing dirs when saving a file',
  group = vim.api.nvim_create_augroup('kickstart-auto-create-dir', { clear = true }),
  pattern = '*',
  callback = function()
    local dir = vim.fn.expand '<afile>:p:h'
    if vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, 'p')
    end
  end,
})

-- vim: ts=2 sts=2 sw=2 et
