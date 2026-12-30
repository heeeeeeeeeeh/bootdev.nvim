local auth = require("bootdev.api.auth")
local state = require("bootdev.state")
local M = {}

---@class Course
---@field uuid string
---@field title string
---@field shortDesc string
---@field metaDesc string
---@field chapters Chapter[]

---@class Chapter
---@field uuid string
---@field title string
---@field slug string
---@field desc string
---@field lessons Lesson[]

local getCourseUrl = function(uuid)
  return Bootdev.config.api_url .. "courses/" .. uuid
end

--- get course from uuid
--- @return Course
M.getCourse = function(uuid)
  if not state.track then
    error("Track has not been selected yet")
  end

  local course =
    auth.makeRequest("get", "api.auth.getCourse", getCourseUrl(uuid), "", nil, {}, false)
  state.course = course
  state:save()
  return course
end

return M
