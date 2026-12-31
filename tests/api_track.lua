local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["api.track"] = MiniTest.new_set()

T["api.track"]["getTracks requests static paths and returns tracks"] = function()
  Child.lua([[
        local calls = {}
        package.loaded["plenary.curl"] = {
            get = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                return {
                    status = 200,
                    body = vim.json.encode({
                        {
                            uuid = "t1",
                            slug = "python",
                            title = "Python",
                            metaDesc = "Python track",
                            courses = {},
                        },
                    }),
                }
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        package.loaded["bootdev.api.track"] = nil
        local Track = require("bootdev.api.track")
        _G.__result = Track.getTracks()
        _G.__calls = calls
    ]])

  Helpers.expect.equality(
    Child.lua_get("_G.__calls[1].url"),
    "https://api.boot.dev/v1/static/paths"
  )
  Helpers.expect.equality(
    Child.lua_get("_G.__calls[1].opts.headers['Content-Type']"),
    "application/json"
  )
  Helpers.expect.equality(Child.lua_get("type(_G.__calls[1].opts.headers.authorization)"), "nil")
  Helpers.expect.equality(Child.lua_get("#_G.__result"), 1)
  Helpers.expect.equality(Child.lua_get("_G.__result[1].slug"), "python")
  Helpers.expect.state(Child, "pending", false)
end

T["api.track"]["getTrack fetches track by slug and saves state"] = function()
  Child.lua([[
        local calls = {}
        package.loaded["plenary.curl"] = {
            get = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                return {
                    status = 200,
                    body = vim.json.encode({
                        uuid = "t1",
                        slug = "python",
                        title = "Python",
                        metaDesc = "Python track",
                        courses = {},
                    }),
                }
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        package.loaded["bootdev.api.track"] = nil
        local Track = require("bootdev.api.track")
        _G.__result = Track.getTrack("python")
        _G.__calls = calls
    ]])

  Helpers.expect.equality(
    Child.lua_get("_G.__calls[1].url"),
    "https://api.boot.dev/v1/static/paths/python"
  )
  Helpers.expect.equality(Child.lua_get("_G.__result.uuid"), "t1")
  Helpers.expect.equality(Child.lua_get("_G.__result.slug"), "python")
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.track.uuid"), "t1")
  Helpers.expect.equality(Child.lua_get("require('bootdev.state').track.slug"), "python")
  Helpers.expect.state(Child, "pending", false)
end

return T
