local Path = require("plenary.path")
local auth = require("bootdev.api.auth")
local store = require("bootdev.store")
local state = require("bootdev.state")
local lessonUtil = require("bootdev.util.lesson")

--- get lesson from endpoint that does not req auth
local getStaticLessonUrl = function(uuid)
  return Path:new(Bootdev.config.api_url, "static", "lessons", uuid).filename
end

local M = {}

---@class LessonFile
---@field name string
---@field content string
---@field isHidden boolean
---@field isReadonly boolean

---@class LessonDataCodeOutput
---@field readme string
---@field progLang string
---@field starterFiles LessonFile[]

---@class Lesson
---@field uuid string
---@field slug string
---@field type "type_code"
---@field title string
---@field chapterUUID string
---@field chapterTitle string
---@field chapterSlug string
---@field courseUUID string
---@field courseTitle string
---@field lessonDataCodeOutput LessonDataCodeOutput

---@class LessonResponse
---@field lesson Lesson

--- gets lesson from url
--- @param uuid  string
M.getLesson = function(uuid)
  if not state.course then
    error("course not selected yet")
  end
  auth.makeRequest(
    "get",
    "api.lesson.getLesson",
    getStaticLessonUrl(uuid),
    {},
    ---@param data LessonResponse
    function(data)
      local lesson = data.lesson
      store.options.lastLesson = lesson.uuid
      state.lesson = lesson
      store:save()
      state:save()
      vim.schedule(lessonUtil.openLession)
    end,
    {},
    false
  )
end

return M
