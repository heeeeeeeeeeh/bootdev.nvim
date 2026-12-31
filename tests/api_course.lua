local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["api.course"] = MiniTest.new_set()

T["api.course"]["getCourse errors when no track is selected"] = function()
  Child.lua([[
        package.loaded["bootdev.api.auth"] = nil
        package.loaded["bootdev.api.course"] = nil
        local Course = require("bootdev.api.course")
        local ok, err = pcall(Course.getCourse, "c1")
        _G.__ok = ok
        _G.__err = tostring(err)
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__ok"), false)
  Helpers.expect.match(Child.lua_get("_G.__err"), "Track has not been selected yet")
end

T["api.course"]["getCourse fetches course and saves state"] = function()
  Child.lua([[
        local state = require("bootdev.state")
        state.track = { uuid = "t1", slug = "python", title = "Python", courses = {} }
        state:save()
        local calls = {}
        package.loaded["plenary.curl"] = {
            get = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                return {
                    status = 200,
                    body = vim.json.encode({
                        uuid = "c1",
                        title = "Course 1",
                        shortDesc = "short",
                        metaDesc = "meta",
                        chapters = {},
                    }),
                }
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        package.loaded["bootdev.api.course"] = nil
        local Course = require("bootdev.api.course")
        _G.__result = Course.getCourse("c1")
        _G.__calls = calls
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__calls[1].url"), "https://api.boot.dev/v1/courses/c1")
  Helpers.expect.equality(Child.lua_get("_G.__result.uuid"), "c1")
  Helpers.expect.equality(Child.lua_get("_G.__result.title"), "Course 1")
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.course.uuid"), "c1")
  Helpers.expect.equality(Child.lua_get("require('bootdev.state').course.uuid"), "c1")
  Helpers.expect.state(Child, "pending", false)
end

return T
