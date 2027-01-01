local Lesson = require("bootdev.api.lesson")
local state = require("bootdev.state")
local lessonUtil = require("bootdev.util.lesson")
local M = {}

---@param courses Lesson[]
M.selectLesson = function(courses)
  local opts = {}
  ---@param item Lesson
  opts.format_item = function(item)
    return item.chapterSlug .. ": " .. item.title
  end
  ---@param item Lesson
  vim.ui.select(courses, opts, function(item, _)
    Lesson.getLesson(item.uuid)
    state.pendingCommands.lesson = true
    state:save()
  end)
end

return M
