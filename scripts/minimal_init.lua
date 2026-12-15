-- Add current directory to 'runtimepath' to be able to use 'lua' files
vim.cmd([[let &rtp.=','.getcwd()]])

-- Set up 'mini.test' and 'mini.doc' only when calling headless Neovim (like with `make test` or `make documentation`)
if #vim.api.nvim_list_uis() == 0 then
    vim.uv = vim.uv or vim.loop

    -- Add 'mini.nvim' to 'runtimepath' to be able to use 'mini.test'
    -- Assumed that 'mini.nvim' is stored in 'deps/mini.nvim'
    vim.cmd("set rtp+=deps/mini.nvim")

    -- Add 'plenary.nvim' to 'runtimepath' (dependency used by plugin)
    local plenary = vim.fs.find("plenary.nvim", { path = vim.fn.stdpath("data"), type = "directory" })[1]
    if plenary then
        vim.cmd("set rtp+=" .. plenary)
    end
    if vim.fn.isdirectory("deps/plenary.nvim") == 1 then
        vim.cmd("set rtp+=deps/plenary.nvim")
    end

    -- Set up 'mini.test'
    require("mini.test").setup()

    -- Set up 'mini.doc'
    require("mini.doc").setup()
end
