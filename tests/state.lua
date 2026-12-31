local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["state"] = MiniTest.new_set()

T["state"]["has defaults"] = function()
  Child.lua([[require("bootdev.state"):init()]])
  Helpers.expect.state(Child, "enabled", false)
  Helpers.expect.state(Child, "pending", false)
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.access_token)"), "nil")
end

T["state"]["init resets flags"] = function()
  Child.lua([[
        local state = require("bootdev.state")
        state.enabled = true
        state.pending = true
        state.access_token = "tok"
        state.lesson = { uuid = "l1" }
        state.track = { uuid = "t1" }
        state.course = { uuid = "c1" }
        state.pendingCommands.lesson = true
        state.pendingCommands.course = true
        state.pendingCommands.track = true
        state:save()
        state:init()
    ]])

  Helpers.expect.state(Child, "enabled", false)
  Helpers.expect.state(Child, "pending", false)
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.access_token)"), "nil")
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.lesson)"), "nil")
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.track)"), "nil")
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.course)"), "nil")
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.pendingCommands.lesson"), false)
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.pendingCommands.course"), false)
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.pendingCommands.track"), false)
end

T["state"]["setters and getter work"] = function()
  Child.lua([[
        local state = require("bootdev.state")
        state:set_enabled()
    ]])
  Helpers.expect.state(Child, "enabled", true)

  Child.lua([[
        local state = require("bootdev.state")
        state:set_disabled()
    ]])
  Helpers.expect.state(Child, "enabled", false)
end

return T
