local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["ui.course"] = MiniTest.new_set()

T["ui.course"]["selectCourse formats, previews, and selects course"] = function()
  Child.lua([[
        local selected = {
            uuid = "c1",
            title = "Course 1",
            metaDesc = "Course meta",
            chapters = {},
        }
        local fetched
        package.loaded["bootdev.api.course"] = {
            getCourse = function(uuid)
                fetched = uuid
                return selected
            end,
        }
        local lessonSelectCalls = 0
        package.loaded["bootdev.commands.lesson"] = {
            BootdevSelectLesson = function()
                lessonSelectCalls = lessonSelectCalls + 1
            end,
        }
        local captured
        vim.ui.select = function(items, opts, on_choice)
            captured = opts
            on_choice(items[1], 1)
        end
        package.loaded["bootdev.ui.course"] = nil
        local state = require("bootdev.state")
        state.pendingCommands.course = true
        state.pendingCommands.lesson = false
        state:save()
        require("bootdev.ui.course").selectCourse({ selected })
        _G.__format = captured.format_item(selected)
        local preview = captured.preview_item(selected)
        _G.__preview_lines = vim.api.nvim_buf_get_lines(preview.buff, 0, -1, false)
        _G.__preview_bufhidden = vim.bo[preview.buff].bufhidden
        _G.__fetched = fetched
        _G.__lessonSelectCalls = lessonSelectCalls
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__format"), "Course 1")
  Helpers.expect.equality(Child.lua_get("_G.__preview_lines[1]"), "Course meta")
  Helpers.expect.equality(Child.lua_get("_G.__preview_bufhidden"), "wipe")
  Helpers.expect.equality(Child.lua_get("_G.__fetched"), "c1")
  Helpers.expect.equality(Child.lua_get("_G.__lessonSelectCalls"), 0)
  Helpers.expect.equality(Child.lua_get("_G.Bootdev.state.pendingCommands.course"), false)
end

T["ui.course"]["selectCourse continues pending lesson selection"] = function()
  Child.lua([[
        local selected = {
            uuid = "c1",
            title = "Course 1",
            metaDesc = "Course meta",
            chapters = {},
        }
        local fetched
        package.loaded["bootdev.api.course"] = {
            getCourse = function(uuid)
                fetched = uuid
                return selected
            end,
        }
        local lessonSelectCalls = 0
        package.loaded["bootdev.commands.lesson"] = {
            BootdevSelectLesson = function()
                lessonSelectCalls = lessonSelectCalls + 1
            end,
        }
        vim.ui.select = function(items, _, on_choice)
            on_choice(items[1], 1)
        end
        package.loaded["bootdev.ui.course"] = nil
        local state = require("bootdev.state")
        state.pendingCommands.course = false
        state.pendingCommands.lesson = true
        state:save()
        require("bootdev.ui.course").selectCourse({ selected })
        _G.__fetched = fetched
        _G.__lessonSelectCalls = lessonSelectCalls
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__fetched"), "c1")
  Helpers.expect.equality(Child.lua_get("_G.__lessonSelectCalls"), 1)
end

return T
