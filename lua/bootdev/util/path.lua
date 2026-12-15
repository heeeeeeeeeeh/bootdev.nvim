local a = require("plenary.async")
M = {}

---@param path Path
M.makeDir = function(path)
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
  if not path:exists() then
    local ok, err = pcall(function()
      path:touch()
    end)
    if not ok then
      return "Failed to make file" .. path:absolute() .. tostring(err)
    end
  end
  return nil
end

return M
