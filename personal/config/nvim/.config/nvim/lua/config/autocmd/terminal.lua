-- Terminal buffers: no line numbers, start in insert mode.
vim.api.nvim_create_augroup("TerminalInsertMode", { clear = true })
vim.api.nvim_create_autocmd("TermOpen", {
  group = "TerminalInsertMode",
  command = "setlocal nonumber norelativenumber | startinsert",
})
