local Track = require("bootdev.api.track")
local trackUI = require("bootdev.ui.track")
local state = require("bootdev.state")
local M = {}

M.BootdevSelectTrack = function()
  local ok, tracks = pcall(Track.getTracks)
  if not ok then
    vim.notify("bootdev.nvim@commands.track.selectTrack: failed to get tracks %s", tracks)
    return
  end
  state.course = nil
  state.lesson = nil
  ---@type vim.ui.select.Opts
  trackUI.selectTrack(tracks)
end

return M
