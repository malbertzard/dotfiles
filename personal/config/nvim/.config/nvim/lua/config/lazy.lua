-- Bootstrap lazy.nvim. Pinned to the commit passed to `git checkout` below.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=main", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
    local pin = vim.fn.system({ "git", "-C", lazypath, "checkout", "6c3bda4aca61a13a9c63f1c1d1b16b9d3be90d7a" })
    if vim.v.shell_error ~= 0 then
        vim.notify("Failed to pin lazy.nvim: " .. pin, vim.log.levels.ERROR)
    end
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Setup lazy.nvim
require("lazy").setup({
    spec = {
        -- import your plugins
        { import = "plugins" },

        { import = "plugins/ui" },
        { import = "plugins/extras" },

        { import = "plugins/file" },
        { import = "plugins/editor" },

        { import = "plugins/git" },
        { import = "plugins/code" },

        { import = "plugins/treesitter" },

    },
    -- Keep the generated lockfile out of the repo (config dir is a symlink into it).
    lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
    -- Configure any other settings here. See the documentation for more details.
    -- colorscheme that will be used when installing plugins.
    install = { colorscheme = { "habamax" } },
    -- Do not pull newer plugin code at startup; versions are set on first install.
    checker = { enabled = false },
})
