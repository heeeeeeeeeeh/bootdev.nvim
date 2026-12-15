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

T["commands"] = MiniTest.new_set()

T["commands"]["init registers BootdevLogin and remove unregisters it"] = function()
    child.lua([[require("bootdev.commands").init()]])
    Helpers.expect.equality(child.lua_get("vim.fn.exists(':BootdevLogin')"), 2)

    child.lua([[require("bootdev.commands").remove()]])
    Helpers.expect.equality(child.lua_get("vim.fn.exists(':BootdevLogin')"), 0)
end

T["commands"]["login command opens url and passes trimmed code to auth.login"] = function()
    child.lua([[
        local opened, prompted, captured
        vim.ui.open = function(url)
            opened = url
            return true
        end
        vim.ui.input = function(_, cb)
            prompted = true
            cb(" 123456 ")
        end
        package.loaded["bootdev.api.auth"] = {
            login = function(code)
                captured = code
            end,
        }
        package.loaded["bootdev.commands.login"] = nil
        require("bootdev.commands.login").loginCmd()
        _G.__opened = opened
        _G.__prompted = prompted
        _G.__captured = captured
    ]])

    Helpers.expect.equality(child.lua_get("_G.__opened"), "https://boot.dev/cli/login")
    Helpers.expect.equality(child.lua_get("_G.__prompted"), true)
    Helpers.expect.equality(child.lua_get("_G.__captured"), " 123456 ")
end

return T
