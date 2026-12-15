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

T["commands"]["login command opens virtual browser and passes its otp to auth.login"] = function()
  child.lua([[
        local virtual_browser = { otp = " 123456 " }
        local prompted, captured
        if vim.fn.has("nvim-0.10") == 1 then
            vim.ui.open = function(url)
                virtual_browser.url = url
                return true
            end
        else
            vim.fn.jobstart = function(command, opts)
                virtual_browser.url = command[2]
                virtual_browser.opts = opts
                virtual_browser.used_legacy = true
                return 1
            end
        end
        vim.ui.input = function(_, cb)
            prompted = true
            cb(virtual_browser.otp)
        end
        package.loaded["bootdev.api.auth"] = {
            login = function(code)
                captured = code
            end,
        }
        package.loaded["bootdev.commands.login"] = nil
        require("bootdev.commands").init()
        vim.cmd("BootdevLogin")
        _G.__opened = virtual_browser.url
        _G.__used_legacy = virtual_browser.used_legacy
        _G.__prompted = prompted
        _G.__captured = captured
    ]])

  Helpers.expect.equality(child.lua_get("_G.__opened"), "https://boot.dev/cli/login")
  if vim.fn.has("nvim-0.10") == 0 then
    Helpers.expect.equality(child.lua_get("_G.__used_legacy"), true)
  end
  Helpers.expect.equality(child.lua_get("_G.__prompted"), true)
  Helpers.expect.equality(child.lua_get("_G.__captured"), " 123456 ")
end

T["commands"]["login command reports when opening the login page fails"] = function()
  if vim.fn.has("nvim-0.10") ~= 1 then
    MiniTest.skip("vim.ui.open is only available in Neovim 0.10+")
  end

  child.lua([[
        local notified
        vim.ui.open = function()
            return nil, "browser unavailable"
        end
        vim.notify = function(message, level)
            notified = { message = message, level = level }
        end
        vim.ui.input = function(_, cb)
            cb(nil)
        end
        package.loaded["bootdev.api.auth"] = { login = function() end }
        package.loaded["bootdev.commands.login"] = nil
        require("bootdev.commands.login").loginCmd()
        _G.__notified = notified
    ]])

  Helpers.expect.equality(
    child.lua_get("_G.__notified.message"),
    "Open this URL to log in: https://boot.dev/cli/login (browser unavailable)"
  )
  Helpers.expect.equality(
    child.lua_get("_G.__notified.level"),
    child.lua_get("vim.log.levels.WARN")
  )
end

return T
