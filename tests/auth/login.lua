local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["auth"] = MiniTest.new_set()

T["auth"]["login posts otp and logs in (live)"] = function()
  if vim.env.BOOTDEV_LIVE_AUTH ~= "1" then
    MiniTest.skip("set BOOTDEV_LIVE_AUTH=1 to run live login test")
  end

  Child.lua([[

        local code = os.getenv("BOOTDEV_OTP_CODE") or ""
        _G.__otp_err = nil
        if code == "" then
          _G.__otp_err = "no otp from tests/python/get_token.py"
          return
        end

        package.loaded["bootdev.api.auth"] = nil
        require("bootdev.api.auth").login(code)
  ]])

  local otp_err = Child.lua_get("_G.__otp_err")
  if otp_err ~= vim.NIL then
    MiniTest.skip(tostring(otp_err))
  end

  local started = vim.wait(2000, function()
    return Child.lua_get("_G.Bootdev.state.pending") == true
      or Child.lua_get("type(_G.Bootdev.state.access_token)") == "string"
  end, 50)
  MiniTest.expect.equality(started, true)

  local done = vim.wait(15000, function()
    return Child.lua_get("_G.Bootdev.state.pending") == false
  end, 100)
  MiniTest.expect.equality(done, true)
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.access_token)"), "string")
  Helpers.expect.equality(
    Child.lua_get("type(require('bootdev.store').options.refresh_token)"),
    "string"
  )
end

T["auth"]["login posts otp and stores access token"] = function()
  Child.lua([[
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

  Helpers.expect.equality(Child.lua_get("#_G.__calls"), 1)
  Helpers.expect.equality(
    Child.lua_get("_G.__calls[1].url"),
    "https://api.boot.dev/v1/auth/otp/login"
  )
  Helpers.expect.equality(
    Child.lua_get("_G.__calls[1].opts.body"),
    vim.json.encode({ otp = "123456" })
  )
  Helpers.expect.state(Child, "access_token", "at")
  Helpers.expect.state(Child, "pending", false)
end

T["auth"]["login ignores canceled and blank otp input"] = function()
  Child.lua([[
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

  Helpers.expect.equality(Child.lua_get("_G.__calls"), 0)
  Helpers.expect.state(Child, "pending", false)
end

T["auth"]["login_with_refresh sends refresh header"] = function()
  Child.lua([[
        local calls = {}
        package.loaded["plenary.curl"] = {
            post = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                opts.callback({ status = 200, body = vim.json.encode({ access_token = "at2", refresh_token = "rt2" }) })
            end,
        }
        require("bootdev.store").set_refresh_token("rtok")
        package.loaded["bootdev.api.auth"] = nil
        local auth = require("bootdev.api.auth")
        auth.login_with_refresh()
        _G.__calls = calls
    ]])

  Helpers.expect.equality(Child.lua_get("#_G.__calls"), 1)
  Helpers.expect.equality(
    Child.lua_get("_G.__calls[1].url"),
    "https://api.boot.dev/v1/auth/refresh"
  )
  Helpers.expect.equality(Child.lua_get("_G.__calls[1].opts.headers.x_refresh_token"), "rtok")
  Helpers.expect.state(Child, "access_token", "at2")
  Helpers.expect.state(Child, "pending", false)
end

T["auth"]["logout clears access token"] = function()
  Child.lua([[
        local calls = {}
        local options = require("bootdev.config").options
        require("bootdev.store").set_refresh_token("rtok")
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

  Helpers.expect.equality(Child.lua_get("_G.__calls[1].opts.headers.x_refresh_token"), "rtok")
  Helpers.expect.equality(Child.lua_get("type(_G.Bootdev.state.access_token)"), "nil")
  Helpers.expect.state(Child, "pending", false)
end

return T
