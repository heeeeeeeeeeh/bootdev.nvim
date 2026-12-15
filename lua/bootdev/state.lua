local log = require("bootdev.util.log")

---@class bootdev.State
---@field enabled boolean
---@field pending boolean Request being made
---@field access_token string?
local state = { enabled = false, pending = false, access_token = nil }

---Sets the state to its original value.
---
function state:init()
    self.enabled = false
    self.pending = false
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
