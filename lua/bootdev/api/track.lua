local auth = require("bootdev.api.auth")
local state = require("bootdev.state")
local M = {}

---@class Track
---@field uuid string
---@field slug string
---@field title string
---@field shortDesc string
---@field metaDesc string
---@field courses Course[]

---@class TracksResponse
---@field tracks Track[]
local getTrackUrl = function()
  return Bootdev.config.api_url .. "static/paths"
end

--- get list of tracks
--- @return Track[]
M.getTracks = function()
  return auth.makeRequest("get", "api.track.getTracks", getTrackUrl(), "", nil, {}, false)
end

--- get info for track given its uuid
--- @param slug string slug for track
--- @return Track
M.getTrack = function(slug)
  ---@class Track
  local track =
    auth.makeRequest("get", "api.track.getTrack", getTrackUrl() .. "/" .. slug, "", nil, {}, false)
  state.track = track
  state:save()
  return track
end

return M
