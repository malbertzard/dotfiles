local api = vim.api

-- Remove trailing whitespace on save, but keep Markdown hard line breaks.
local TrimWhiteSpaceGrp = api.nvim_create_augroup("TrimWhiteSpaceGrp", { clear = true })
api.nvim_create_autocmd("BufWritePre", {
  group = TrimWhiteSpaceGrp,
  callback = function(args)
    if vim.bo[args.buf].filetype == "markdown" then
      return
    end
    vim.cmd([[%s/\s\+$//e]])
  end,
})

-- don't auto comment new line
api.nvim_create_autocmd("BufEnter", { command = [[set formatoptions-=cro]] })
