M = {}

M.init = function()
    vim.api.nvim_create_user_command(
        "BootdevLogin",
        require("bootdev.commands.login").loginCmd,
        { desc = "Login to Bootdev" }
    )
end

M.remove = function()
    vim.api.nvim_del_user_command("BootdevLogin")
end

return M
