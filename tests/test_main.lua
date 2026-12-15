local Helpers = dofile("tests/helpers.lua")

local child = Helpers.new_child_neovim()

local T = MiniTest.new_set({
    hooks = {
        pre_case = function()
            child.restart({ "-u", "scripts/minimal_init.lua" })
            child.lua([[require("bootdev").setup()]])
        end,
        post_once = child.stop,
    },
})

T["main"] = MiniTest.new_set()

T["main"]["enable initializes state, command, and data dir"] = function()
    local base = vim.fn.tempname()
    vim.fn.mkdir(base, "p")
    local dir = base .. "/bootdev-main"
    child.lua(string.format(
        [[
            local Path = require("plenary.path")
            _G.Bootdev.config.data_location = Path:new(%q)
            local calls = { login = 0 }
            package.loaded["bootdev.api.auth"] = {
                login_with_refresh = function() calls.login = calls.login + 1 end,
            }
            package.loaded["bootdev.main"] = nil
            local main = require("bootdev.main")
            local state = require("bootdev.state")
            state:init()
            state:save()
            main.enable("test_main_enable")
            _G.__calls = calls
            _G.__dir_exists = Path:new(%q):exists()
        ]],
        dir,
        dir
    ))

    Helpers.expect.state(child, "enabled", true)
    Helpers.expect.equality(child.lua_get("vim.fn.exists(':BootdevLogin')"), 2)
    Helpers.expect.equality(child.lua_get("_G.__dir_exists"), true)
    Helpers.expect.equality(child.lua_get("_G.__calls.login"), 0)
    vim.fn.delete(dir, "rf")
end

T["main"]["enable logs in when refresh_token configured"] = function()
    local base = vim.fn.tempname()
    vim.fn.mkdir(base, "p")
    local dir = base .. "/bootdev-main-refresh"
    child.lua(string.format(
        [[
            local Path = require("plenary.path")
            _G.Bootdev.config.data_location = Path:new(%q)
            vim.fn.mkdir(%q, "p")
            require("bootdev.store").set_refresh_token("rtok")
            local calls = { login = 0 }
            package.loaded["bootdev.api.auth"] = {
                login_with_refresh = function() calls.login = calls.login + 1 end,
            }
            package.loaded["bootdev.main"] = nil
            local main = require("bootdev.main")
            local state = require("bootdev.state")
            state:init()
            state:save()
            main.enable("test_main_enable_refresh")
            _G.__calls = calls
        ]],
        dir,
        dir
    ))

    Helpers.expect.equality(child.lua_get("_G.__calls.login"), 1)
    vim.fn.delete(dir, "rf")
end

T["main"]["disable removes command and disables state"] = function()
    local base = vim.fn.tempname()
    vim.fn.mkdir(base, "p")
    local dir = base .. "/bootdev-main-disable"
    child.lua(string.format(
        [[
            local Path = require("plenary.path")
            _G.Bootdev.config.data_location = Path:new(%q)
            package.loaded["bootdev.api.auth"] = { login_with_refresh = function() end }
            package.loaded["bootdev.main"] = nil
            local main = require("bootdev.main")
            local state = require("bootdev.state")
            state:init(); state:save()
            main.enable("x")
            main.disable("x")
        ]],
        dir
    ))

    Helpers.expect.state(child, "enabled", false)
    Helpers.expect.equality(child.lua_get("vim.fn.exists(':BootdevLogin')"), 0)
    vim.fn.delete(dir, "rf")
end

return T
