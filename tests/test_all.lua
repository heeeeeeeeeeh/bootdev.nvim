local Helpers = dofile("tests/helpers.lua")
local Job = require("plenary.job")

Child = Helpers.new_child_neovim()

local T = MiniTest.new_set({
  hooks = {
    pre_once = function()
      local job = Job:new({
        command = "python",
        args = { "tests/python/get_token.py" },
      })
      local res = job:sync(60000)
      if job.code ~= 0 then
        Setup_err = "get_token.py failed: " .. table.concat(job:stderr_result(), "\n")
        error(Setup_err)
      end
      vim.env.BOOTDEV_OTP_CODE = vim.trim(table.concat(res or {}, ""))
    end,
    pre_case = function()
      if Setup_err then
        error(Setup_err)
      end
      local dir = vim.fn.tempname()
      vim.fn.mkdir(dir, "p")
      Child.restart({ "-u", "scripts/minimal_init.lua" })
      Child.lua(string.format(
        [[local Path = require("plenary.path")
          require("bootdev").setup({ data_location = %q })
          require("bootdev").enable()
        ]],
        dir
      ))
    end,
    post_once = Child.stop,
  },
})

T["main"] = require("tests.main")
T["API"] = require("tests.API")
T["commands"] = require("tests.commands")
T["config"] = require("tests.config")
T["state"] = require("tests.state")
T["util.path"] = require("tests.util_path")
T["auth"] = require("tests.auth.login")

return T
