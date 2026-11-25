return {
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        ---@type snacks.Config
        opts = {
            scratch = {
                enabled = true,
                ft = "markdown"
            },
        },
        keys = {
            { "<leader>m.", function() Snacks.scratch() end,            desc = "Toggle Scratch Buffer" },
            { "<leader>bd", function() Snacks.bufdelete() end,          desc = "Delete Buffer" },
            { "<leader>fR", function() Snacks.rename.rename_file() end, desc = "Rename File" },
            { "<leader>Tt", function() Snacks.terminal.toggle() end,    desc = "Toggle Terminal" },
        },
    }
}
