local Helpers = dofile("tests/helpers.lua")

local child = Helpers.new_child_neovim()

local T = MiniTest.new_set({
  hooks = {
    pre_case = function()
      child.restart({ "-u", "scripts/minimal_init.lua" })
      child.lua([[
                require("bootdev").setup()
                require("bootdev.store").set_refresh_token("rtok")
                local state = require("bootdev.state")
                state:init()
                state:save()
            ]])
    end,
    post_once = child.stop,
  },
})

T["auth"] = MiniTest.new_set()

T["auth"]["login posts otp and stores access token"] = function()
  child.lua([[
        local calls = {}
        package.loaded["plenary.curl"] = {
            post = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                opts.callback({ status = 200, body = vim.json.encode({ access_token = "at", refresh_token = "rt" }) })
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        local auth = require("bootdev.api.auth")
        auth.login(" 123456 ")
        _G.__calls = calls
    ]])

  Helpers.expect.equality(child.lua_get("#_G.__calls"), 1)
  Helpers.expect.equality(
    child.lua_get("_G.__calls[1].url"),
    "https://api.boot.dev/v1/auth/otp/login"
  )
  Helpers.expect.equality(
    child.lua_get("_G.__calls[1].opts.body"),
    vim.json.encode({ otp = "123456" })
  )
  Helpers.expect.state(child, "access_token", "at")
  Helpers.expect.state(child, "pending", false)
end

T["auth"]["login ignores canceled and blank otp input"] = function()
  child.lua([[
        local calls = 0
        package.loaded["plenary.curl"] = {
            post = function()
                calls = calls + 1
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        local auth = require("bootdev.api.auth")
        auth.login(nil)
        auth.login("   ")
        _G.__calls = calls
    ]])

  Helpers.expect.equality(child.lua_get("_G.__calls"), 0)
  Helpers.expect.state(child, "pending", false)
end

T["auth"]["login_with_refresh sends refresh header"] = function()
  child.lua([[
        local calls = {}
        package.loaded["plenary.curl"] = {
            post = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                opts.callback({ status = 200, body = vim.json.encode({ access_token = "at2", refresh_token = "rt2" }) })
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        local auth = require("bootdev.api.auth")
        auth.login_with_refresh()
        _G.__calls = calls
    ]])

  Helpers.expect.equality(child.lua_get("#_G.__calls"), 1)
  Helpers.expect.equality(
    child.lua_get("_G.__calls[1].url"),
    "https://api.boot.dev/v1/auth/refresh"
  )
  Helpers.expect.equality(child.lua_get("_G.__calls[1].opts.headers.x_refresh_token"), "rtok")
  Helpers.expect.state(child, "access_token", "at2")
  Helpers.expect.state(child, "pending", false)
end

T["auth"]["logout clears access token"] = function()
  child.lua([[
        local calls = {}
        _G.Bootdev.state.access_token = "old"
        package.loaded["plenary.curl"] = {
            post = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                opts.callback({ status = 200, body = vim.json.encode({}) })
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        local auth = require("bootdev.api.auth")
        auth.logout()
        _G.__calls = calls
    ]])

  Helpers.expect.equality(child.lua_get("#_G.__calls"), 1)
  Helpers.expect.equality(child.lua_get("_G.__calls[1].url"), "https://api.boot.dev/v1/auth/logout")
  Helpers.expect.equality(child.lua_get("_G.__calls[1].opts.headers.x_refresh_token"), "rtok")
  Helpers.expect.equality(child.lua_get("type(_G.Bootdev.state.access_token)"), "nil")
  Helpers.expect.state(child, "pending", false)
end

return T
