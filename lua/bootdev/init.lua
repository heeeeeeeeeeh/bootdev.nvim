local main = require("bootdev.main")
local config = require("bootdev.config")

local Bootdev = {}

--- Toggle the plugin by calling the `enable`/`disable` methods respectively.
function Bootdev.toggle()
    if _G.Bootdev.config == nil then
        _G.Bootdev.config = config.options
    end

    main.toggle("public_api_toggle")
end

--- Initializes the plugin, sets event listeners and internal state.
function Bootdev.enable(scope)
    if _G.Bootdev.config == nil then
        _G.Bootdev.config = config.options
    end

    main.toggle(scope or "public_api_enable")
end

--- Disables the plugin, clear highlight groups and autocmds, closes side buffers and resets the internal state.
function Bootdev.disable()
    main.toggle("public_api_disable")
end

-- setup Bootdev options and merge them with user provided ones.
function Bootdev.setup(opts)
    _G.Bootdev.config = config.setup(opts)
end

_G.Bootdev = Bootdev

return _G.Bootdev
