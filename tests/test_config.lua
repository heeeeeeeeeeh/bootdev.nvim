local Helpers = dofile("tests/helpers.lua")

local child = Helpers.new_child_neovim()

local T = MiniTest.new_set({
    hooks = {
        pre_case = function()
            child.restart({ "-u", "scripts/minimal_init.lua" })
        end,
        post_once = child.stop,
    },
})

T["config"] = MiniTest.new_set()

T["config"]["has defaults"] = function()
    child.lua([[require("bootdev").setup()]])

    Helpers.expect.config(child, "debug", false)
    Helpers.expect.config(child, "frontend_url", "https://boot.dev/")
    Helpers.expect.config(child, "api_url", "https://api.boot.dev/")
    Helpers.expect.equality(child.lua_get("type(_G.Bootdev.config.refresh_token)"), "nil")
    Helpers.expect.equality(child.lua_get("type(_G.Bootdev.config.data_location)"), "table")
    Helpers.expect.equality(
        child.lua_get("_G.Bootdev.config.data_location.filename"):match("bootdev$") ~= nil,
        true
    )
end

T["config"]["overrides new values"] = function()
    child.lua([[
        local Path = require("plenary.path")
        require("bootdev").setup({
            debug = true,
            frontend_url = "https://example.com/",
            api_url = "https://api.example.com/",
            refresh_token = "rtok",
            data_location = Path:new("/tmp/bootdev-test-data"),
        })
    ]])

    Helpers.expect.config(child, "debug", true)
    Helpers.expect.config(child, "frontend_url", "https://example.com/")
    Helpers.expect.config(child, "api_url", "https://api.example.com/")
    Helpers.expect.config(child, "refresh_token", "rtok")
    Helpers.expect.equality(child.lua_get("_G.Bootdev.config.data_location.filename"), "/tmp/bootdev-test-data")
end

return T
