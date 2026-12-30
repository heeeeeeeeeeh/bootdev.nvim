local M = {}

local trackCommands = require("bootdev.commands.track")
local courseCommands = require("bootdev.commands.course")
local lessonCommands = require("bootdev.commands.lesson")

M.init = function()
  vim.api.nvim_create_user_command(
    "BootdevLogin",
    require("bootdev.commands.login").loginCmd,
    { desc = "Login to Bootdev" }
  )
  vim.api.nvim_create_user_command(
    "BootdevSelectTrack",
    trackCommands.BootdevSelectTrack,
    { desc = "Get Bootdev Track" }
  )
  vim.api.nvim_create_user_command(
    "BootdevSelectCourse",
    courseCommands.BootdevSelectCourse,
    { desc = "Get Bootdev Course" }
  )
  vim.api.nvim_create_user_command(
    "BootdevSelectLesson",
    lessonCommands.BootdevSelectLesson,
    { desc = "Get Bootdev Lesson" }
  )
end

M.remove = function()
  vim.api.nvim_del_user_command("BootdevLogin")
  vim.api.nvim_del_user_command("BootdevSelectTrack")
  vim.api.nvim_del_user_command("BootdevSelectCourse")
  vim.api.nvim_del_user_command("BootdevSelectLesson")
end

return M
