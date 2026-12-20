local settings = require("settings")
local M = {
    "williamboman/mason.nvim",
    dependencies = {
        "williamboman/mason-lspconfig.nvim", module="mason",
        "neovim/nvim-lspconfig",
    },
    config = function()
        -- install_root_dir = path.concat({ vim.fn.stdpath("data"), "mason" }),
        require("mason").setup()

        -- Nix already provides these (see home features development/*);
        -- settings.lsp_servers/tools still list them for lspconfig setup,
        -- but Mason must not download pinned-elsewhere duplicates.
        local nix_lsp = {
            rust_analyzer = true,
            gopls = true,
            pyright = true,
            lua_ls = true,
            jsonls = true,
            yamlls = true,
            marksman = true,
            texlab = true,
        }
        local nix_tools = {
            rustfmt = true,
            glow = true,
            stylua = true,
            isort = true,
            black = true,
            prettierd = true,
        }

        -- ensure tools (except LSPs) are installed
        local mr = require("mason-registry")
        local function install_ensured()
            for _, tool in ipairs(settings.tools) do
                if nix_tools[tool] then
                    goto continue
                end
                local p = mr.get_package(tool)
                if not p:is_installed() then
                    p:install()
                end
                ::continue::
            end
        end
        if mr.refresh then
            mr.refresh(install_ensured)
        else
            install_ensured()
        end

        -- install LSPs not provided by Nix
        local mason_servers = vim.tbl_filter(function(s)
            return not nix_lsp[s]
        end, settings.lsp_servers)
        require("mason-lspconfig").setup({ ensure_installed = mason_servers })
    end,
}

return M
