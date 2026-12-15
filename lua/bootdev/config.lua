local log = require("bootdev.util.log")
local Path = require("plenary.path")

local Bootdev = {}

--- Bootdev configuration with its default values.
---
---@class Bootdev.Config
---@field debug boolean Prints useful logs about what event are triggered, and reasons actions are executed.
---@field frontend_url string front end url
---@field api_url string
---@field data_location Path path to store persistant data
--- Default values:
---@eval return MiniDoc.afterlines_to_code(MiniDoc.current.eval_section)
Bootdev.options = {
  debug = false,
  frontend_url = "https://boot.dev/",
  api_url = "https://api.boot.dev/",
  data_location = Path:new(vim.fn.stdpath("data"), "bootdev"),
}

---@private
local defaults = vim.deepcopy(Bootdev.options)

--- Defaults Bootdev options by merging user provided options with the default plugin values.
---
---@param options table Module config table. See |Bootdev.options|.
---
---@private
function Bootdev.defaults(options)
  local merged = vim.deepcopy(vim.tbl_deep_extend("keep", options or {}, defaults or {}))
  for k in pairs(Bootdev.options) do
    Bootdev.options[k] = nil
  end
  for k, v in pairs(merged) do
    Bootdev.options[k] = v
  end

  -- let your user know that they provided a wrong value, this is reported when your plugin is executed.
  assert(type(Bootdev.options.debug) == "boolean", "`debug` must be a boolean (`true` or `false`).")

  return Bootdev.options
end

--- Define your bootdev setup.
---
---@param options table Module config table. See |Bootdev.options|.
---
---@usage `require("bootdev").setup()` (add `{}` with your |Bootdev.options| table)
function Bootdev.setup(options)
  Bootdev.options = Bootdev.defaults(options or {})

  log.warn_deprecation(Bootdev.options)

  return Bootdev.options
end

return Bootdev
