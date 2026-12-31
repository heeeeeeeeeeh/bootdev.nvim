local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["ui.track"] = MiniTest.new_set()

T["ui.track"]["selectTrack formats, previews, and selects track"] = function()
  Child.lua([[
        local selected = {
            uuid = "t1",
            slug = "python",
            title = "Python",
            metaDesc = "Python track",
            courses = {},
        }
        local fetched
        package.loaded["bootdev.api.track"] = {
            getTrack = function(slug)
                fetched = slug
                return { uuid = "t1", slug = slug, title = "Python" }
            end,
        }
        local captured
        vim.ui.select = function(items, opts, on_choice)
            captured = opts
            on_choice(items[1], 1)
        end
        package.loaded["bootdev.ui.track"] = nil
        local state = require("bootdev.state")
        state.pendingCommands.course = false
        state:save()
        local UI = require("bootdev.ui.track")
        UI.selectTrack({ selected })
        _G.__format = captured.format_item(selected)
        local preview = captured.preview_item(selected)
        _G.__preview_lines = vim.api.nvim_buf_get_lines(preview.buff, 0, -1, false)
        _G.__preview_bufhidden = vim.bo[preview.buff].bufhidden
        _G.__fetched = fetched
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__format"), "Python")
  Helpers.expect.equality(Child.lua_get("_G.__preview_lines[1]"), "Python track")
  Helpers.expect.equality(Child.lua_get("_G.__preview_bufhidden"), "wipe")
  Helpers.expect.equality(Child.lua_get("_G.__fetched"), "python")
end

T["ui.track"]["selectTrack continues pending course selection"] = function()
  Child.lua([[
        local selected = {
            uuid = "t1",
            slug = "python",
            title = "Python",
            metaDesc = "Python track",
            courses = {},
        }
        local fetched
        package.loaded["bootdev.api.track"] = {
            getTrack = function(slug)
                fetched = slug
                return { uuid = "t1", slug = slug, title = "Python" }
            end,
        }
        local courseSelectCalls = 0
        package.loaded["bootdev.commands.course"] = {
            BootdevSelectCourse = function()
                courseSelectCalls = courseSelectCalls + 1
            end,
        }
        vim.ui.select = function(items, _, on_choice)
            on_choice(items[1], 1)
        end
        package.loaded["bootdev.ui.track"] = nil
        local state = require("bootdev.state")
        state.pendingCommands.course = true
        state:save()
        require("bootdev.ui.track").selectTrack({ selected })
        _G.__fetched = fetched
        _G.__courseSelectCalls = courseSelectCalls
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__fetched"), "python")
  Helpers.expect.equality(Child.lua_get("_G.__courseSelectCalls"), 1)
end

return T
