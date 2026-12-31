local Lesson = require("bootdev.api.lesson")
local state = require("bootdev.state")
local M = {}

---@param courses Lesson[]
M.selectLesson = function(courses)
  local opts = {}
  ---@param item Lesson
  opts.format_item = function(item)
    return item.chapterSlug .. ": " .. item.title
  end
  ---@param item Lesson
  opts.preview_item = function(item)
    local buff = vim.api.nvim_create_buf(false, true)
    local lines = vim.split((item.lessonData and item.lessonData.readme) or "", "\n", { plain = true })
    vim.api.nvim_buf_set_lines(buff, 0, 0, false, lines)
    vim.bo[buff].bufhidden = "wipe"
    vim.bo[buff].filetype = "markdown"
    return { buff = buff }
  end
  vim.ui.select(courses, opts, function(item, _)
    Lesson.getLesson(item.uuid)
    state.pendingCommands.lesson = true
    state:save()
  end)
end
return M
