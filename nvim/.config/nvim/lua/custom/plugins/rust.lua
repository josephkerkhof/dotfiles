-- rustaceanvim starts rust-analyzer itself. Do not enable it through vim.lsp.
vim.g.rustaceanvim = {
  server = {
    capabilities = require('blink.cmp').get_lsp_capabilities(),
  },
}

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('rust-keymaps', { clear = true }),
  pattern = 'rust',
  callback = function(event)
    local map = function(keys, command, desc)
      vim.keymap.set('n', keys, '<cmd>RustLsp ' .. command .. '<cr>', { buffer = event.buf, desc = desc })
    end
    map('<leader>rr', 'runnables', '[R]ust [R]un target')
    map('<leader>rd', 'debuggables', '[R]ust [D]ebug target')
    map('<leader>re', 'explainError', '[R]ust [E]xplain error')
    map('<leader>rm', 'expandMacro', '[R]ust expand [M]acro')
  end,
})
