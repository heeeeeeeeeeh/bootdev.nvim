local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["main"] = MiniTest.new_set()

T["main"]["enable initializes state, command, and data dir"] = function()
  Child.lua(string.format([[
            local Path = require("plenary.path")
            local calls = { login = 0 }
            package.loaded["bootdev.api.auth"] = {
                login_with_refresh = function() calls.login = calls.login + 1 end,
            }
            package.loaded["bootdev.main"] = nil
            local main = require("bootdev.main")
            main.disable("test_main_enable")
            main.enable("test_main_enable")
            _G.__calls = calls
            _G.__dir_exists = Path:new(_G.Bootdev.config.data_location):exists()
        ]]))

  Helpers.expect.state(Child, "enabled", true)
  Helpers.expect.equality(Child.lua_get("vim.fn.exists(':BootdevLogin')"), 2)
  Helpers.expect.equality(Child.lua_get("_G.__dir_exists"), true)
  Helpers.expect.equality(Child.lua_get("_G.__calls.login"), 0)
end

T["main"]["enable logs in when refresh_token configured"] = function()
  Child.lua(string.format([[
            require("bootdev.store").set_refresh_token("rtok")
            local calls = { login = 0 }
            package.loaded["bootdev.api.auth"] = {
                login_with_refresh = function() calls.login = calls.login + 1 end,
            }
            require("bootdev.main").disable("test_main_enable_refresh")
            require("bootdev.store").set_refresh_token("rok")
            package.loaded["bootdev.main"] = nil
            local main = require("bootdev.main")
            main.enable("test_main_enable_refresh")
            _G.__calls = calls
        ]]))

  Helpers.expect.equality(Child.lua_get("_G.__calls.login"), 1)
end

T["main"]["disable removes command and disables state"] = function()
  local base = vim.fn.tempname()
  vim.fn.mkdir(base, "p")
  local dir = base .. "/bootdev-main-disable"
  Child.lua(string.format(
    [[
            local Path = require("plenary.path")
            package.loaded["bootdev.api.auth"] = { login_with_refresh = function() end }
            package.loaded["bootdev.main"] = nil
            local main = require("bootdev.main")
            local state = require("bootdev.state")
            main.enable("x")
            main.disable("x")
        ]],
    dir
  ))

  Helpers.expect.state(Child, "enabled", false)
  Helpers.expect.equality(Child.lua_get("vim.fn.exists(':BootdevLogin')"), 0)
  vim.fn.delete(dir, "rf")
end

T["auth"] = MiniTest.new_set()

return T
