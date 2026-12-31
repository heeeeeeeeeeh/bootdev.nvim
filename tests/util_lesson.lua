local Helpers = dofile("tests/helpers.lua")

local T = MiniTest.new_set()

T["util.lesson"] = MiniTest.new_set()

T["util.lesson"]["getLessonNum returns first segment of chapterSlug"] = function()
  Child.lua([[
        local state = require("bootdev.state")
        state.lesson = { chapterSlug = "2-3-something" }
        _G.__num = require("bootdev.util.lesson").getLessonNum()
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__num"), "2")
end

T["util.lesson"]["getLessonNum handles multi-digit chapter numbers"] = function()
  Child.lua([[
        local state = require("bootdev.state")
        state.lesson = { chapterSlug = "12-intro" }
        _G.__num = require("bootdev.util.lesson").getLessonNum()
    ]])

  Helpers.expect.equality(Child.lua_get("_G.__num"), "12")
end

return T
