local log = require("bootdev.util.log")

local Bootdev = {}

--- Bootdev configuration with its default values.
---
---@type table
--- Default values:
---@eval return MiniDoc.afterlines_to_code(MiniDoc.current.eval_section)
Bootdev.options = {
    -- Prints useful logs about what event are triggered, and reasons actions are executed.
    debug = false,
}

---@private
local defaults = vim.deepcopy(Bootdev.options)

--- Defaults Bootdev options by merging user provided options with the default plugin values.
---
---@param options table Module config table. See |Bootdev.options|.
---
---@private
function Bootdev.defaults(options)
    Bootdev.options =
        vim.deepcopy(vim.tbl_deep_extend("keep", options or {}, defaults or {}))

    -- let your user know that they provided a wrong value, this is reported when your plugin is executed.
    assert(
        type(Bootdev.options.debug) == "boolean",
        "`debug` must be a boolean (`true` or `false`)."
    )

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
