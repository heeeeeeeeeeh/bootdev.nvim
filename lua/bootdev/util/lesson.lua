local state = require("bootdev.state")
local M = {}

M.getLessonNum = function()
  return vim.split(state.lesson.chapterSlug, "-")[1]
end

return M
