local settings = require("settings")

local themes = {
  gruvbox_16 = {
    "RRethy/base16-nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.opt.background = settings.brightness
      vim.cmd([[colorscheme base16-gruvbox-material-dark-medium]])
    end,
  },
}

return themes[settings.theme] or themes.gruvbox_16
