local Course = require("bootdev.api.course")
local state = require("bootdev.state")
local M = {}

---@param courses Course[]
M.selectCourse = function(courses)
  local opts = {}
  ---@param item Course
  opts.format_item = function(item)
    return item.title
  end
  ---@param item Course
  opts.preview_item = function(item)
    local buff = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buff, 0, 0, false, vim.split(item.metaDesc or "", "\n", { plain = true }))
    vim.bo[buff].bufhidden = "wipe"
    return { buff = buff }
  end
  vim.ui.select(courses, opts, function(item, _)
    Course.getCourse(item.uuid)
    local lessonCommand = require("bootdev.commands.lesson")
    state.pendingCommands.course = false
    state:save()
    if state.pendingCommands.lesson then
      lessonCommand.BootdevSelectLesson()
    end
  end)
end
return M
