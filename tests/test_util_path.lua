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

T["util.path"] = MiniTest.new_set()

T["util.path"]["makeDir creates missing directory"] = function()
    local dir = vim.fn.tempname()
    child.lua(string.format(
        [[
            local Path = require("plenary.path")
            local makeDir = require("bootdev.util.path").makeDir
            _G.__res = makeDir(Path:new(%q))
            _G.__exists = Path:new(%q):exists()
        ]],
        dir,
        dir
    ))

    Helpers.expect.equality(child.lua_get("type(_G.__res)"), "nil")
    Helpers.expect.equality(child.lua_get("_G.__exists"), true)
    vim.fn.delete(dir, "rf")
end

T["util.path"]["makeDir errors when parent missing"] = function()
    local base = vim.fn.tempname()
    local dir = base .. "/bootdev-test"
    child.lua(string.format(
        [[
            local Path = require("plenary.path")
            local makeDir = require("bootdev.util.path").makeDir
            _G.__res = makeDir(Path:new(%q))
            _G.__exists = Path:new(%q):exists()
        ]],
        dir,
        dir
    ))

    Helpers.expect.equality(child.lua_get("type(_G.__res)"), "string")
    Helpers.expect.equality(child.lua_get("_G.__exists"), false)
    vim.fn.delete(base, "rf")
end

T["util.path"]["makeDir is no-op when directory exists"] = function()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    child.lua(string.format(
        [[
            local Path = require("plenary.path")
            local makeDir = require("bootdev.util.path").makeDir
            _G.__res = makeDir(Path:new(%q))
        ]],
        dir
    ))

    Helpers.expect.equality(child.lua_get("type(_G.__res)"), "nil")
    vim.fn.delete(dir, "rf")
end

return T
