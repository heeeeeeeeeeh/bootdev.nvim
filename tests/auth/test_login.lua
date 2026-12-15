local Helpers = dofile("tests/helpers.lua")

local child = Helpers.new_child_neovim()

local T = MiniTest.new_set({
  hooks = {
    pre_case = function()
      child.restart({ "-u", "scripts/minimal_init.lua" })
      child.lua([[
                require("bootdev").setup()
<<<<<<< HEAD
                require("bootdev.store").set_refresh_token("rtok")
=======
                require("bootdev.store").options.refresh_token = "rtok"
>>>>>>> c3cce2f (fix: restore LuaLS CI configuration)
                local state = require("bootdev.state")
                state:init()
                state:save()
            ]])
    end,
    post_once = child.stop,
  },
})

T["auth"] = MiniTest.new_set()

T["auth"]["login posts otp and logs in (live)"] = function()
  if vim.env.BOOTDEV_LIVE_AUTH ~= "1" then
    MiniTest.skip("set BOOTDEV_LIVE_AUTH=1 to run live login test")
  end
  if vim.fn.executable("python") ~= 1 then
    MiniTest.skip("python not available")
  end
  if vim.fn.filereadable("tests/python/get_token.py") ~= 1 then
    MiniTest.skip("tests/python/get_token.py missing")
  end

  child.lua([[
        local Path = require("plenary.path")
        local dir = vim.fn.tempname()
        vim.fn.mkdir(dir, "p")
        _G.Bootdev.config.data_location = Path:new(dir)
        require("bootdev.store").init()

        local Job = require("plenary.job")
        local res = Job:new({
          command = "python",
          args = { "tests/python/get_token.py" },
        }):sync(60000)
        local code = vim.trim(table.concat(res or {}, ""))
        _G.__otp_err = nil
        if code == "" then
          _G.__otp_err = "no otp from tests/python/get_token.py"
          return
        end

        package.loaded["bootdev.api.auth"] = nil
        require("bootdev.api.auth").login(code)
  ]])

  local otp_err = child.lua_get("_G.__otp_err")
  if otp_err ~= vim.NIL then
    MiniTest.skip(tostring(otp_err))
  end

  local started = vim.wait(2000, function()
    return child.lua_get("_G.Bootdev.state.pending") == true
      or child.lua_get("type(_G.Bootdev.state.access_token)") == "string"
  end, 50)
  MiniTest.expect.equality(started, true)

  local done = vim.wait(15000, function()
    return child.lua_get("_G.Bootdev.state.pending") == false
  end, 100)
  MiniTest.expect.equality(done, true)
  Helpers.expect.equality(child.lua_get("type(_G.Bootdev.state.access_token)"), "string")
  Helpers.expect.equality(child.lua_get("type(require('bootdev.store').options.refresh_token)"), "string")
end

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
