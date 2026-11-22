local M = {}

---@param on_attach fun(client, buffer)
function M.on_attach(on_attach)
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
      local buffer = args.buf
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      on_attach(client, buffer)
    end,
  })
end

local spell_langs = { 'en', 'de' }

function M.switch_spell_lang()
  local current_lang = vim.api.nvim_get_option_value("spelllang", {})
  local idx = vim.fn.index(spell_langs, current_lang)
  local next_lang = spell_langs[(idx + 1) % #spell_langs + 1]

  vim.api.nvim_set_option_value("spelllang", next_lang, {})
  vim.api.nvim_out_write('Spell checking language switched to ' .. next_lang .. '\n')
end

return M
