local M = {}
local auth = require("bootdev.api.auth")
local options = require("bootdev.config").options

M.loginCmd = function()
    local url = options.frontend_url .. "cli/login"
    local cmd, err = vim.ui.open(url)
    if not cmd then
        vim.notify(
            "Open this URL to log in: " .. url .. " (" .. tostring(err) .. ")",
            vim.log.levels.WARN
        )
    end
    vim.ui.input({ prompt = "Enter OTP code" }, function(code)
        auth.login(code)
    end)
end

return M
