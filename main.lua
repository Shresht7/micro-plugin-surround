VERSION = "0.1.0"

-- Library
local micro = import("micro")
local config = import("micro/config")
local buffer = import("micro/buffer")

-- Surround Symbol Pairs
local surroundSymbols = {
    { "\"", "\"" },
    { "'",  "'" },
    { "(",  ")" },
    { "[",  "]" },
    { "{",  "}" },
    { "<",  ">" },
    { "`",  "`" }
}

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

    -- Get selection range
    local a, b = cursor.CurSelection[1], cursor.CurSelection[2]
    local startLoc = buffer.Loc(a.X, a.Y)
    local endLoc = buffer.Loc(b.X, b.Y)

    -- Swap if selection is backwards
    if startLoc:GreaterThan(endLoc) then
        startLoc, endLoc = endLoc, startLoc
    end

    -- Surround selection with open and close
    buf:Insert(endLoc, close) -- Insert endLoc first so that startLoc doesn't shift
    buf:Insert(startLoc, open)

    -- Reset selection after surrounding
    cursor:ResetSelection()
end

-- ========
-- HANDLERS
-- ========

---comment
---@param bp BufPane
---@param r Rune
function preRune(bp, r)
    -- skip if no selection
    if bp.Cursor:HasSelection() ~= true then
        return true
    end

    -- check if we typed a surround symbol
    for _, s in ipairs(surroundSymbols) do
        if r == s[1] or r == s[2] then
            -- surround the selection with the symbol pair
            surround(bp, { s[1], s[2] })
            return false
        end
    end
end

-- ====
-- INIT
-- ====

--- Plugin Initialization. Called after buffers are ready
function init()
    config.MakeCommand("surround", surround, config.NoComplete)
end
