local Helpers = dofile("tests/helpers.lua")

local child = Helpers.new_child_neovim()

local T = MiniTest.new_set({
    hooks = {
        pre_case = function()
            child.restart({ "-u", "scripts/minimal_init.lua" })
            child.lua([[
                require("bootdev").setup()
                local state = require("bootdev.state")
                state:init()
                state:save()
            ]])
        end,
        post_once = child.stop,
    },
})

T["state"] = MiniTest.new_set()

T["state"]["has defaults"] = function()
    Helpers.expect.state(child, "enabled", false)
    Helpers.expect.state(child, "pending", false)
    Helpers.expect.equality(child.lua_get("type(_G.Bootdev.state.access_token)"), "nil")
end

T["state"]["init resets flags"] = function()
    child.lua([[
        local state = require("bootdev.state")
        state.enabled = true
        state.pending = true
        state.access_token = "tok"
        state:init()
    ]])

    Helpers.expect.state(child, "enabled", false)
    Helpers.expect.state(child, "pending", false)
    Helpers.expect.equality(child.lua_get("_G.Bootdev.state.access_token"), "tok")
end

T["state"]["setters and getter work"] = function()
    child.lua([[
        local state = require("bootdev.state")
        state:set_enabled()
    ]])
    Helpers.expect.state(child, "enabled", true)

    child.lua([[
        local state = require("bootdev.state")
        state:set_disabled()
    ]])
    Helpers.expect.state(child, "enabled", false)
end

return T
