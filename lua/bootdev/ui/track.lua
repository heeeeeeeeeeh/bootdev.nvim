local Track = require("bootdev.api.track")
local M = {}

---@param tracks Track[]
M.selectTrack = function(tracks)
  local opts = {}
  ---@param item Track
  opts.format_item = function(item)
    return item.title
  end
  ---@param item Track
  opts.preview_item = function(item)
    local buff = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buff, 0, 0, false, vim.split(item.metaDesc or "", "\n", { plain = true }))
    vim.bo[buff].bufhidden = "wipe"
    return { buff = buff }
  end
  ---@param item Track
  vim.ui.select(tracks, opts, function(item, _)
    Track.getTrack(item.slug)
    local courseCommands = require("bootdev.commands.course")
    if Bootdev.state.pendingCommands.course then
      courseCommands.BootdevSelectCourse()
    end
  end)
end
return M
