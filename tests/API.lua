local Helpers = dofile("tests/helpers.lua")

-- See https://github.com/echasnovski/mini.nvim/blob/main/lua/mini/test.lua for more documentation

local T = MiniTest.new_set()

-- Tests related to the `setup` method.
T["setup()"] = MiniTest.new_set()

T["setup()"]["sets exposed methods and default options value"] = function()
  Child.lua([[require('bootdev').setup()]])

  -- global object that holds your plugin information
  Helpers.expect.global_type(Child, "_G.Bootdev", "table")

  -- public methods
  Helpers.expect.global_type(Child, "_G.Bootdev.toggle", "function")
  Helpers.expect.global_type(Child, "_G.Bootdev.disable", "function")
  Helpers.expect.global_type(Child, "_G.Bootdev.enable", "function")

  -- config
  Helpers.expect.global_type(Child, "_G.Bootdev.config", "table")

  -- assert the value, and the type
  Helpers.expect.config(Child, "debug", false)
  Helpers.expect.config_type(Child, "debug", "boolean")
end

T["setup()"]["overrides default values"] = function()
  Child.lua([[require('bootdev').setup({
        -- write all the options with a value different than the default ones
        debug = true,
    })]])

  -- assert the value, and the type
  Helpers.expect.config(Child, "debug", true)
  Helpers.expect.config_type(Child, "debug", "boolean")
end

return T
