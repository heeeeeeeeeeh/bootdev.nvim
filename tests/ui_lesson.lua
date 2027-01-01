local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["ui.lesson"] = MiniTest.new_set()

T["ui.lesson"]["selectLesson formats, previews, and selects lesson"] = function()
  Child.lua([[
        local selected = {
            uuid = "l1",
            title = "Intro",
            chapterSlug = "1-chapter",
            lessonData = { readme = "# Hello" },
        }
        local fetched
        package.loaded["bootdev.api.lesson"] = {
            getLesson = function(uuid)
                fetched = uuid
            end,
        }
        local captured
        vim.ui.select = function(items, opts, on_choice)
            captured = opts
            on_choice(items[1], 1)
        end
        package.loaded["bootdev.ui.lesson"] = nil
        local state = require("bootdev.state")
        state.pendingCommands.lesson = false
        state:save()
        require("bootdev.ui.lesson").selectLesson({ selected })
        _G.__format = captured.format_item(selected)
        _G.__fetched = fetched
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__format"), "1-chapter: Intro")
  Helpers.expect.equality(Child.lua_get("_G.__fetched"), "l1")
end

return T
