local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["commands.select"] = MiniTest.new_set()

T["commands.select"]["course starts track selection when no track selected"] = function()
  Child.lua([[
        local trackCalls = 0
        package.loaded["bootdev.commands.track"] = {
            BootdevSelectTrack = function()
                trackCalls = trackCalls + 1
            end,
        }
        local uiCalled = false
        package.loaded["bootdev.ui.course"] = {
            selectCourse = function()
                uiCalled = true
            end,
        }
        package.loaded["bootdev.commands.course"] = nil
        local state = require("bootdev.state")
        state.track = nil
        state.pendingCommands.course = false
        state:save()
        require("bootdev.commands.course").BootdevSelectCourse()
        _G.__trackCalls = trackCalls
        _G.__uiCalled = uiCalled
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__trackCalls"), 1)
  Helpers.expect.equality(Child.lua_get("_G.__uiCalled"), false)
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.pendingCommands.course"), true)
  Helpers.expect.equality(Child.lua_get("require('bootdev.state').pendingCommands.course"), true)
end

T["commands.select"]["course opens course picker for selected track"] = function()
  Child.lua([[
        local selectedCourses
        package.loaded["bootdev.ui.course"] = {
            selectCourse = function(courses)
                selectedCourses = courses
            end,
        }
        package.loaded["bootdev.commands.track"] = {
            BootdevSelectTrack = function()
                error("should not be called")
            end,
        }
        package.loaded["bootdev.commands.course"] = nil
        local state = require("bootdev.state")
        state.track = {
            uuid = "t1",
            courses = { { uuid = "c1" }, { uuid = "c2" } },
        }
        state.lesson = { uuid = "l1" }
        state.pendingCommands.course = true
        state:save()
        require("bootdev.commands.course").BootdevSelectCourse()
        _G.__selected = selectedCourses
    ]])

  Helpers.expect.equality(Child.lua_get("#_G.__selected"), 2)
  Helpers.expect.equality(Child.lua_get("_G.__selected[2].uuid"), "c2")
  Helpers.expect.equality(Child.lua_get("type(require('bootdev.state').lesson)"), "nil")
end

T["commands.select"]["lesson starts course selection when no course selected"] = function()
  Child.lua([[
        local courseCalls = 0
        package.loaded["bootdev.commands.course"] = {
            BootdevSelectCourse = function()
                courseCalls = courseCalls + 1
            end,
        }
        local uiCalled = false
        package.loaded["bootdev.ui.lesson"] = {
            selectLesson = function()
                uiCalled = true
            end,
        }
        package.loaded["bootdev.commands.lesson"] = nil
        local state = require("bootdev.state")
        state.course = nil
        state.pendingCommands.lesson = false
        state:save()
        require("bootdev.commands.lesson").BootdevSelectLesson()
        _G.__courseCalls = courseCalls
        _G.__uiCalled = uiCalled
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__courseCalls"), 1)
  Helpers.expect.equality(Child.lua_get("_G.__uiCalled"), false)
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.pendingCommands.lesson"), true)
  Helpers.expect.equality(Child.lua_get("require('bootdev.state').pendingCommands.lesson"), true)
end

T["commands.select"]["lesson flattens chapter lessons for selected course"] = function()
  Child.lua([[
        local selectedLessons
        package.loaded["bootdev.ui.lesson"] = {
            selectLesson = function(lessons)
                selectedLessons = lessons
            end,
        }
        package.loaded["bootdev.commands.course"] = {
            BootdevSelectCourse = function()
                error("should not be called")
            end,
        }
        package.loaded["bootdev.commands.lesson"] = nil
        local state = require("bootdev.state")
        state.course = {
            uuid = "c1",
            chapters = {
                { uuid = "ch1", lessons = { { uuid = "l1" }, { uuid = "l2" } } },
                { uuid = "ch2", lessons = { { uuid = "l3" } } },
            },
        }
        state.pendingCommands.lesson = false
        state:save()
        require("bootdev.commands.lesson").BootdevSelectLesson()
        _G.__selected = selectedLessons
    ]])

  Helpers.expect.equality(Child.lua_get("#_G.__selected"), 3)
  Helpers.expect.equality(Child.lua_get("_G.__selected[1].uuid"), "l1")
  Helpers.expect.equality(Child.lua_get("_G.__selected[2].uuid"), "l2")
  Helpers.expect.equality(Child.lua_get("_G.__selected[3].uuid"), "l3")
end

T["commands.select"]["track resets selections and opens track picker"] = function()
  Child.lua([[
        package.loaded["bootdev.api.track"] = {
            getTracks = function()
                return {
                    { uuid = "t1", slug = "python", title = "Python" },
                    { uuid = "t2", slug = "rust", title = "Rust" },
                }
            end,
        }
        local selectedTracks
        package.loaded["bootdev.ui.track"] = {
            selectTrack = function(tracks)
                selectedTracks = tracks
            end,
        }
        package.loaded["bootdev.commands.track"] = nil
        local state = require("bootdev.state")
        state.course = { uuid = "c1" }
        state.lesson = { uuid = "l1" }
        state:save()
        require("bootdev.commands.track").BootdevSelectTrack()
        _G.__selected = selectedTracks
    ]])

  Helpers.expect.equality(Child.lua_get("#_G.__selected"), 2)
  Helpers.expect.equality(Child.lua_get("_G.__selected[1].slug"), "python")
  Helpers.expect.equality(Child.lua_get("type(require('bootdev.state').course)"), "nil")
  Helpers.expect.equality(Child.lua_get("type(require('bootdev.state').lesson)"), "nil")
end

T["commands.select"]["track notifies when fetching tracks fails"] = function()
  Child.lua([[
        package.loaded["bootdev.api.track"] = {
            getTracks = function()
                error("network down")
            end,
        }
        local uiCalls = 0
        package.loaded["bootdev.ui.track"] = {
            selectTrack = function()
                uiCalls = uiCalls + 1
            end,
        }
        local notified
        vim.notify = function(message, level)
            notified = { message = message, level = level }
        end
        package.loaded["bootdev.commands.track"] = nil
        require("bootdev.commands.track").BootdevSelectTrack()
        _G.__notified = notified
        _G.__uiCalls = uiCalls
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__uiCalls"), 0)
  Helpers.expect.match(Child.lua_get("_G.__notified.message"), "failed to get tracks")
end

return T
