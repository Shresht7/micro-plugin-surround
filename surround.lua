VERSION = "0.1.0"

-- Library
local config = import("micro/config")
local buffer = import("micro/buffer")
local util = import("micro/util")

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

---@param sym string
---@return string?, string?
local function getPair(sym)
    for _, s in ipairs(surroundSymbols) do
        if sym == s[1] or sym == s[2] then
            return s[1], s[2]
        end
    end
    return nil, nil
end

---@param buf Buffer
---@return boolean
local function hasAnySelection(buf)
    local cursors = buf:GetCursors()
    for i = 1, #cursors do
        if cursors[i]:HasSelection() then
            return true
        end
    end
    return false
end

--- Surround the selection with given symbols
---@param buf Buffer
---@param cursor Cursor
---@param open string
---@param close string
local function surroundCursor(buf, cursor, open, close)
    -- Get selection start and end
    local a, b = cursor.CurSelection[1], cursor.CurSelection[2]
    local startLoc = buffer.Loc(a.X, a.Y)
    local endLoc = buffer.Loc(b.X, b.Y)

    -- Swap if selection is backwards
    if startLoc:GreaterThan(endLoc) then
        startLoc, endLoc = endLoc, startLoc
    end

    -- Insert endLoc first so that startLoc doesn't shift
    buf:Insert(endLoc, close)
    buf:Insert(startLoc, open)

    -- Shift the selection to stay on the inner text so that we can stack surround pairs
    local openLen = util.CharacterCountInString(open)
    local newStart = buffer.Loc(startLoc.X + openLen, startLoc.Y)
    local newEnd = endLoc
    if startLoc.Y == endLoc.Y then
        newEnd = buffer.Loc(endLoc.X + openLen, endLoc.Y)
    end

    -- Update selection
    cursor:SetSelectionStart(newStart)
    cursor:SetSelectionEnd(newEnd)
    cursor:GotoLoc(newEnd)
end


-- ========
-- COMMANDS
-- ========

---@param bp BufPane
---@param args string[]
local function surround(bp, args)
    local buf = bp.Buf

    -- skip if there is no selection
    if not hasAnySelection(buf) then
        return true
    end

    -- Get surround arguments
    local open, close
    if #args <= 0 then
        open, close = "\"", "\""
    elseif #args == 1 then
        open, close = getPair(args[1])
        if not open or not close then
            open, close = args[1], args[1]
        end
    else
        open, close = args[1], args[2]
    end

    local cursors = buf:GetCursors()
    for i = #cursors, 1, -1 do
        local cursor = cursors[i]
        if cursor:HasSelection() then
            surroundCursor(buf, cursor, open, close)
        end
    end
end

-- ========
-- HANDLERS
-- ========

--- Surround the selected text when a matching symbol is typed
---@param bp BufPane
---@param r string
function preRune(bp, r)
    -- skip auto-surround if the setting is disabled
    if not bp.Buf.Settings["surround.auto"] then
        return true
    end

    -- Get the pair for the typed rune
    local open, close = getPair(r)
    if not open or not close then
        return true -- not a surround char
    end

    local cursors = bp.Buf:GetCursors()
    if #cursors == 0 then
        return true -- no cursors
    end

    -- Only auto-surround when all cursors have selections.
    -- This avoids mixed selection/non-selection cases because preRune can only
    -- swallow or allow the typed rune globally
    for i = 1, #cursors do
        if not cursors[i]:HasSelection() then
            return true
        end
    end

    -- Surround all selected cursors
    for i = #cursors, 1, -1 do
        surroundCursor(bp.Buf, cursors[i], open, close)
    end

    return false
end

-- ====
-- INIT
-- ====

--- Plugin Pre-Initialization
function preinit()
    -- Configuration Options
    config.RegisterCommonOption("surround", "auto", true)
end

--- Plugin Initialization. Called after buffers are ready
function init()
    -- Commands
    config.MakeCommand("surround", surround, config.NoComplete)

    -- Runtime Files
    config.AddRuntimeFile("surround", config.RTHelp, "help/surround.md")
end
