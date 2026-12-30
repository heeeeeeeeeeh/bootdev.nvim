local state = require("bootdev.state")
local courseUI = require("bootdev.ui.course")
local trackCommands = require("bootdev.commands.track")
local M = {}

M.BootdevSelectCourse = function()
  if not state.track then
    state.pendingCommands.course = true
    state:save()
    trackCommands.BootdevSelectTrack()
    return
  end
  state.lesson = nil

  courseUI.selectCourse(state.track.courses)
end

return M
