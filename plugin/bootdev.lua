-- You can use this loaded variable to enable conditional parts of your plugin.
if _G.BootdevLoaded then
    return
end

_G.BootdevLoaded = true

vim.api.nvim_create_user_command("Bootdev", function()
    require("bootdev").toggle()
end, {})
