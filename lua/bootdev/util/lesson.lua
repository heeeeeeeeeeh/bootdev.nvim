local state = require("bootdev.state")
local Path = require("plenary.path")
local M = {}

M.getLessonNum = function()
  if not state.lesson then
    error("Lesson not selected")
  end
  return vim.split(state.lesson.chapterSlug, "-")[1]
end

--- Return the lesson data in Lesson object
--- @return LessonDataCodeOutput
M.getLessonData = function()
  if not state.lesson then
    error("Lesson not selected")
  end

  if state.lesson.lessonDataCodeOutput then
    return state.lesson.lessonDataCodeOutput
  else
    error("Unsupported lesson data")
  end
end

--- Return the readme in lesson
--- @return string
M.getReadme = function()
  if not state.lesson then
    error("Lesson not selected")
  end
  return M.getLessonData().readme
end

--- create and open files
M.createStarterFiles = function()
  local lessonData = M.getLessonData()
  if lessonData.starterFiles then
    for _, file in ipairs(lessonData.starterFiles) do
      ---@type Path
      local filePath = Path:new(Bootdev.config.data_location, file.name)
      if not filePath:exists() then
        filePath:write(file.content, "w")
      end
      table.insert(state.fileBufs, vim.fn.bufadd(tostring(filePath)))
      vim.api.nvim_buf_call(state.fileBufs[#state.fileBufs], vim.cmd.edit)
    end
  end
end

M.openLession = function()
  vim.cmd("tabnew")
  state.tab_id = vim.api.nvim_get_current_tabpage()

  local readBuf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(readBuf, 0, -1, true, vim.split(M.getReadme(), "\n"))
  vim.bo[readBuf].filetype = "markdown"
  local win = Snacks.win.new({
    buf = readBuf,
    position = "left",
    width = 0.3,
    ft = "markdown",
    wo = { wrap = true, linebreak = true },
  })
  state.readWinId = win.win
  win:show()
  M.createStarterFiles()

  state:save()
end

return M
