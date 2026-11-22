-- Set up the folding configuration
vim.o.foldenable = false
vim.o.foldlevel = 99
vim.o.fillchars = 'fold:\\'

vim.opt.foldmethod = "expr"
vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99

vim.o.foldtext = 'v:lua.CustomFoldText()'

function CustomFoldText()
  local fs = vim.v.foldstart

  while vim.fn.getline(fs):match('^%s*$') do
    local next = vim.fn.nextnonblank(fs + 1)
    if next == 0 then
      -- No non-blank line left; fall back to the fold start instead of looping.
      fs = vim.v.foldstart
      break
    end
    fs = next
  end

  local line
  if fs > vim.v.foldend then
    line = vim.fn.getline(vim.v.foldstart)
  else
    line = vim.fn.getline(fs):gsub('\t', string.rep(' ', vim.o.tabstop))
  end

  local w = vim.fn.winwidth(0) - vim.o.foldcolumn - (vim.wo.number and 8 or 0)
  local foldSize = 1 + vim.v.foldend - vim.v.foldstart
  local foldSizeStr = " " .. foldSize .. " lines "
  local foldLevelStr = string.rep("+--", vim.v.foldlevel)
  local expansionString = string.rep(" ", math.max(0, w - vim.fn.strwidth(foldSizeStr .. line .. foldLevelStr)))
  return line .. expansionString .. foldSizeStr .. foldLevelStr
end
