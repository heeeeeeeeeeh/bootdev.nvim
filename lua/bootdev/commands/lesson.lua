local state = require("bootdev.state")
local lessonUI = require("bootdev.ui.lesson")
local courseCommands = require("bootdev.commands.course")
local M = {}

M.BootdevSelectLesson = function()
  if not state.course then
    state.pendingCommands.lesson = true
    state:save()
    courseCommands.BootdevSelectCourse()
    return
  end

  local lessons = {}
  for _, item in ipairs(state.course.chapters) do
    vim.list_extend(lessons, item.lessons)
  end

  lessonUI.selectLesson(lessons)
end

return M
