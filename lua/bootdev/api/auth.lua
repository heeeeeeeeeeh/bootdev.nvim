local store = require("bootdev.store")
local M = {}
local log = require("bootdev.util.log")
local curl = require("plenary.curl")
local options = require("bootdev.config").options
local state = require("bootdev.state")

local getAuthUrl = function()
  return options.api_url .. "v1/auth/"
end

local function getCurlError(err, scope)
  state.pending = false
  state:save()
  log.notify(scope, vim.log.levels.ERROR, false, err.message)
end

---Response from POST /v1/auth/otp/login

---@class bootdev.LoginResponse
---@field access_token string Sent as the Bearer token
---@field refresh_token string Used to get a new access token

---@class bootdev.User
---@field id string          -- placeholder
---@field email string       -- placeholder
---@field handle? string     -- placeholder; ? means it may be nil

---@param method string HTTP Method of request
---@param scope string Function which was called
---@param url string
---@param body string|table
---@param finish function Function to call when server responses
---@param headers table
---@param auth boolean add Auth header
local function makeRequest(method, scope, url, body, finish, headers, auth)
  if state.pending then
    log.debug(scope, "Request already running")
    return
  end
  headers = vim.tbl_deep_extend("force", { content_type = "application/json" }, headers)

  if auth then
    headers = vim.tbl_deep_extend(
      "force",
      { authorization = "Bearer " .. _G.Bootdev.state.access_token },
      headers
    )
  end
  state.pending = true
  state:save()
  curl[method](url, {
    headers = headers,
    body = body,
    callback = function(res)
      state.pending = false
      if res.status ~= 200 then
        local body = res.body or ""
        log.debug(scope, "%s", vim.print(body))
        return
      end
      local ok, json = pcall(vim.json.decode, res.body)
      if not ok then
        log.debug(scope, "invalid json")
        return
      end
      finish(json)
      state:save()
    end,
    on_error = function(err)
      getCurlError(err, "auth.login")
    end,
  })
end

--- Login to bootdev with otp code
---@param code string OTP code
M.login = function(code)
  code = type(code) == "string" and vim.trim(code) or ""
  if code == "" then
    log.debug("auth.login", "Provide a code")
    return
  end
  makeRequest(
    "post",
    "auth.login",
    getAuthUrl() .. "otp/login",
    vim.json.encode({
      otp = code,
    }),
    ---@param data bootdev.LoginResponse
    function(data)
      state.access_token = data.access_token
      store.set_refresh_token(data.refresh_token)
      state:save()
      store.save()
      log.debug("auth.login", "got refresh_token and access_token")
    end,
    {},
    false
  )
end

M.login_with_refresh = function()
  local refresh_token = store.get_refresh_token()
  if not refresh_token then
    log.debug("auth.login_with_refresh", "need refresh_token")
    return
  end
  makeRequest(
    "post",
    "auth.login_with_refresh",
    getAuthUrl() .. "refresh",
    {},
    ---@param data bootdev.LoginResponse
    function(data)
      state.access_token = data.access_token
      state:save()
      log.notify("auth.login_with_refresh", vim.log.levels.INFO, true, "Logged in")
    end,
    { x_refresh_token = refresh_token },
    false
  )
end

M.logout = function()
  local refresh_token = store.get_refresh_token()
  if not refresh_token then
    log.debug("auth.logout", "need refresh_token")
    return
  end

  makeRequest(
    "post",
    "auth.login_with_refresh",
    getAuthUrl() .. "logout",
    {},
    ---@param data bootdev.LoginResponse
    function(data)
      state.access_token = nil
      store.set_refresh_token(nil)
      store.save()
      state:save()
      log.notify("auth.logout", vim.log.levels.INFO, true, "Logged out")
    end,
    { x_refresh_token = refresh_token },
    false
  )
end

return M
