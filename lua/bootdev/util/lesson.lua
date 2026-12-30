local state = require("bootdev.state")
M = {}

M.getLessonNum = function()
  return vim.split(state.lesson.chapterSlug, "-")[1]
end
