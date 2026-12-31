local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["api.lesson"] = MiniTest.new_set()

T["api.lesson"]["getLesson errors when no course is selected"] = function()
  Child.lua([[
        package.loaded["bootdev.api.auth"] = nil
        package.loaded["bootdev.api.lesson"] = nil
        local Lesson = require("bootdev.api.lesson")
        local ok, err = pcall(Lesson.getLesson, "l1")
        _G.__ok = ok
        _G.__err = tostring(err)
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__ok"), false)
  Helpers.expect.match(Child.lua_get("_G.__err"), "course not selected yet")
end

T["api.lesson"]["getLesson fetches lesson and saves state and store"] = function()
  Child.lua([[
        local state = require("bootdev.state")
        state.course = { uuid = "c1", title = "Course 1", chapters = {} }
        state:save()
        local calls = {}
        package.loaded["plenary.curl"] = {
            get = function(url, opts)
                table.insert(calls, { url = url, opts = opts })
                opts.callback({
                    status = 200,
                    body = vim.json.encode({
                        lesson = {
                            uuid = "l1",
                            slug = "intro",
                            type = "type_code",
                            title = "Intro",
                            chapterSlug = "1-chapter",
                            courseUUID = "c1",
                            lessonData = {
                                readme = "# Hello",
                                progLang = "python",
                                starterFiles = {},
                            },
                        },
                    }),
                })
            end,
        }
        package.loaded["bootdev.api.auth"] = nil
        package.loaded["bootdev.api.lesson"] = nil
        local Lesson = require("bootdev.api.lesson")
        Lesson.getLesson("l1")
        _G.__calls = calls
    ]])

  Helpers.expect.match(Child.lua_get("_G.__calls[1].url"), "static/lessons/l1")
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.lesson.uuid"), "l1")
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.lesson.title"), "Intro")
  Helpers.expect.equality(Child.lua_get("require('bootdev.store').options.lastLesson"), "l1")
  Helpers.expect.state(Child, "pending", false)
  local last_lesson = Child.lua_get([[
        (function()
            local opts = require("bootdev.config").options
            local path = require("plenary.path").new(opts.data_location):joinpath("store.json")
            return vim.json.decode(path:read()).lastLesson
        end)()
    ]])
  Helpers.expect.equality(last_lesson, "l1")
end

return T
