local M = {}
local Path = require("plenary.path")

---@param path Path|string
M.makeDir = function(path)
  if type(path) == "string" then
    path = Path:new(path)
  end
  if not path:exists() then
    local ok, err = pcall(function()
      path:mkdir()
    end)
    if not ok then
      return "Failed to make folder " .. path:absolute() .. tostring(err)
    end
  end
  return nil
end

---@param path Path
M.makeFile = function(path)
  if type(path) == "string" then
    path = Path:new(path)
  end

  if not path:exists() then
    local ok, err = pcall(function()
      path:touch()
    end)
    if not ok then
      return "Failed to make file " .. path:absolute() .. ": " .. tostring(err)
    end
  end
  return nil
end

return M
