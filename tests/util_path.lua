local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["util.path"] = MiniTest.new_set()

T["util.path"]["makeDir creates missing directory"] = function()
  local dir = vim.fn.tempname()
  Child.lua(string.format(
    [[
            local Path = require("plenary.path")
            local makeDir = require("bootdev.util.path").makeDir
            _G.__res = makeDir(Path:new(%q))
            _G.__exists = Path:new(%q):exists()
        ]],
    dir,
    dir
  ))

  Helpers.expect.equality(Child.lua_get("type(_G.__res)"), "nil")
  Helpers.expect.equality(Child.lua_get("_G.__exists"), true)
  vim.fn.delete(dir, "rf")
end

T["util.path"]["makeDir errors when parent missing"] = function()
  local base = vim.fn.tempname()
  local dir = base .. "/bootdev-test"
  Child.lua(string.format(
    [[
            local Path = require("plenary.path")
            local makeDir = require("bootdev.util.path").makeDir
            _G.__res = makeDir(Path:new(%q))
            _G.__exists = Path:new(%q):exists()
        ]],
    dir,
    dir
  ))

  Helpers.expect.equality(Child.lua_get("type(_G.__res)"), "string")
  Helpers.expect.equality(Child.lua_get("_G.__exists"), false)
  vim.fn.delete(base, "rf")
end

T["util.path"]["makeDir is no-op when directory exists"] = function()
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  Child.lua(string.format(
    [[
            local Path = require("plenary.path")
            local makeDir = require("bootdev.util.path").makeDir
            _G.__res = makeDir(Path:new(%q))
        ]],
    dir
  ))

  Helpers.expect.equality(Child.lua_get("type(_G.__res)"), "nil")
  vim.fn.delete(dir, "rf")
end

return T
