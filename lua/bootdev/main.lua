local log = require("bootdev.util.log")
local state = require("bootdev.state")
local commands = require("bootdev.commands")
<<<<<<< HEAD
local options = require("bootdev.config").options
local auth = require("bootdev.api.auth")
local store = require("bootdev.store")
local makeDataDir = require("bootdev.util.path").makeDir
=======
>>>>>>> d038cc7 (add/remove plugins in enable/disable)

-- internal methods
local main = {}

-- Toggle the plugin by calling the `enable`/`disable` methods respectively.
--
---@param scope string: internal identifier for logging purposes.
---@private
function main.toggle(scope)
  if state.get_enabled(state) then
    log.debug(scope, "bootdev is now disabled!")

    return main.disable(scope)
  end

  log.debug(scope, "bootdev is now enabled!")

  main.enable(scope)
end

--- Initializes the plugin, sets event listeners and internal state.
---
--- @param scope string: internal identifier for logging purposes.
---@private
function main.enable(scope)
  if state.get_enabled(state) then
    log.debug(scope, "bootdev is already enabled")

    return
  end
  local err = makeDataDir(options.data_location)
  if err ~= nil then
    log.notify(scope, vim.log.levels.ERROR, true, "Could not init plugin")
    log.debug(scope, err)
    return
  end

  store.init()
  state.set_enabled(state)

  -- saves the state globally to `_G.Bootdev.state`
  state.save(state)
  commands.init()
  if Bootdev.store.refresh_token then
    auth.login_with_refresh()
  end
end

--- Disables the plugin for the given tab, clear highlight groups and autocmds, closes side buffers and resets the internal state.
---
--- @param scope string: internal identifier for logging purposes.
---@private
function main.disable(scope)
  if not state.get_enabled(state) then
    log.debug(scope, "bootdev is already disabled")

    return
  end

  state.set_disabled(state)

  -- saves the state globally to `_G.Bootdev.state`
  state.save(state)
  commands.remove()
end

return main
