local log = require("bootdev.util.log")

---@class bootdev.commands.PendingCommands
---@field lesson boolean
---@field course boolean
---@field track boolean
local pendingCommands = { lesson = false, course = false, track = false }

---@class bootdev.State
---@field enabled boolean
---@field pending boolean Request being made
---@field access_token string?
---@field lesson Lesson?
---@field track Track?
---@field course Course?
---@field pendingCommands bootdev.commands.PendingCommands
---@field tab_id number?
---@field readBuf number?
---@field fileBufs number[]
---@field readWinId number?
local state = {
  enabled = false,
  pending = false,
  access_token = nil,
  lesson = nil,
  track = nil,
  pendingCommands = pendingCommands,
  tab_id = nil,
  readWinId = nil,
  fileBufs = {},
}

---Sets the state to its original value.
---
function state:init()
  self.enabled = false
  self.pending = false
  self.access_token = nil
  self.lesson = nil
  self.track = nil
  self.course = nil
  self.pendingCommands.lesson = false
  self.pendingCommands.course = false
  self.pendingCommands.track = false
  self.tab_id = nil
end

---Saves the state in the global _G.Bootdev.state object.
---
function state:save()
  log.debug("state.save", "saving state globally to _G.Bootdev.state")

  _G.Bootdev.state = self
end

--- Sets the global state as enabled.
---
function state:set_enabled()
  self.enabled = true
end

--- Sets the global state as disabled.
---
function state:set_disabled()
  self.enabled = false
end

---Whether the Bootdev is enabled or not.
---
---@return boolean: the `enabled` state value.
function state:get_enabled()
  return self.enabled
end

return state
