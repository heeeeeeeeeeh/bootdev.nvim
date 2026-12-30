local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["config"] = MiniTest.new_set()

T["config"]["has defaults"] = function()
  Child.lua([[require("bootdev").setup()]])
  Helpers.expect.config(Child, "debug", false)
  Helpers.expect.config(Child, "frontend_url", "https://boot.dev/")
  Helpers.expect.config(Child, "api_url", "https://api.boot.dev/v1/")
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.config.refresh_token)"), "nil")
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.config.data_location)"), "string")
  Helpers.expect.equality(
    Child.lua_get("_G.Bootdev.config.data_location"):match("bootdev$") ~= nil,
    true
  )
end

T["config"]["overrides new values"] = function()
  Child.lua([[
        local Path = require("plenary.path")
        require("bootdev").setup({
            debug = true,
            frontend_url = "https://example.com/",
            api_url = "https://api.example.com/",
            refresh_token = "rtok",
            data_location = Path:new("/tmp/bootdev-test-data"),
        })
    ]])

  Helpers.expect.config(Child, "debug", true)
  Helpers.expect.config(Child, "frontend_url", "https://example.com/")
  Helpers.expect.config(Child, "api_url", "https://api.example.com/")
  Helpers.expect.config(Child, "refresh_token", "rtok")
  Helpers.expect.equality(
    Child.lua_get("_G.Bootdev.config.data_location.filename"),
    "/tmp/bootdev-test-data"
  )
end

return T
