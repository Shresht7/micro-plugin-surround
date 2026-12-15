VERSION = "0.1.0"

-- Library
local micro = import("micro")
local config = import("micro/config")

-- ========
-- COMMANDS
-- ========

---@param bp BufPane
---@param args string[]
local function surround(bp, args)
    local buf = bp.Buf
    local cursor = bp.Cursor

    -- skip if there is no selection
    if cursor:HasSelection() ~= true then
        return true
    end

    -- Get surround arguments
    local open, close
    if #args <= 0 then
        open, close = "\"", "\""
    elseif #args == 1 then
        open, close = args[1], args[1]
    else
        open, close = args[1], args[2]
    end

    micro.InfoBar():Message("Surround with " .. open .. close)

    -- TODO: actually surround selection with arg1 and arg2
end

-- ====
-- INIT
-- ====

--- Plugin Initialization. Called after buffers are ready
function init()
    config.MakeCommand("surround", surround, config.NoComplete)
end
