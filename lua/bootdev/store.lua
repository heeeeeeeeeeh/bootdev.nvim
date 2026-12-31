local options = require("bootdev.config").options
local log = require("bootdev.util.log")
local Path = require("plenary.path")

local function getStorePath()
  return Path:new(options.data_location):joinpath("store.json")
end

local defaults = {
  refresh_token = nil,
  lastLesson = nil,
}

local store = {
  ---@class bootdev.StoreOptions
  ---@field refresh_token string?
  ---@field lastLesson string?
  options = vim.deepcopy(defaults),
}

--- load data from store file if it exists
store.init = function()
  local store_path = getStorePath()
  local json
  if store_path:exists() then
    local ok, file = pcall(function()
      return store_path:read()
    end)
    if not ok then
      log.debug("store.init", "could not read %s: %s", tostring(store_path), tostring(file))
    else
      local decoded_ok, decoded = pcall(vim.json.decode, file)
      if not decoded_ok or type(decoded) ~= "table" then
        log.debug(
          "store.init",
          "store file at %s is not valid JSON: %s",
          tostring(store_path),
          tostring(decoded)
        )
      else
        json = decoded
      end
    end
  end
  store.options = vim.tbl_deep_extend("force", defaults, json or {})
  Bootdev.store = store.options
end

store.save = function()
  Bootdev.store = store.options
  local store_path = getStorePath()
  local ok, err = pcall(function()
    store_path:write(vim.json.encode(store.options), "w", 384) -- 0600
  end)
  if not ok then
    log.debug("store.save", "could not write %s: %s", tostring(store_path), tostring(err))
  end
end

---@param token string? nil clears the token
store.set_refresh_token = function(token)
  store.options.refresh_token = token
  store.save()
end

---@return string? nil
store.get_refresh_token = function()
  return store.options.refresh_token
end

return store
