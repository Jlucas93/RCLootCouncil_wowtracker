local _, ns = ...

local addon = LibStub("AceAddon-3.0"):GetAddon("RCLootCouncil")
local Data = ns.Data

local VotingColumn = {}
ns.VotingColumn = VotingColumn

local COL_NAME = "wowtrackerBis"
local RETRY_SECONDS = 0.5
local MAX_RETRIES = 20

local LABELS = {
    [Data.STATE_BIS] = "BiS",
    [Data.STATE_OBTAINED] = "Já tem",
    [Data.STATE_NOT_BIS] = "—",
    [Data.STATE_NO_DATA] = "—",
}

local COLORS = {
    [Data.STATE_BIS] = { 0.30, 0.85, 0.40 },
    [Data.STATE_OBTAINED] = { 0.60, 0.60, 0.60 },
    [Data.STATE_NOT_BIS] = { 0.45, 0.45, 0.45 },
    [Data.STATE_NO_DATA] = { 0.45, 0.45, 0.45 },
}

-- Ordem igual à das respostas do RCLootCouncil: número menor sobe.
local SORT_RANK = {
    [Data.STATE_BIS] = 1,
    [Data.STATE_OBTAINED] = 2,
    [Data.STATE_NOT_BIS] = 3,
    [Data.STATE_NO_DATA] = 3,
}

local function votingFrame()
    return addon:GetModule("RCVotingFrame", true)
end

local function currentItemID()
    local frame = votingFrame()
    if not frame then
        return nil
    end
    local lootTable = frame.GetLootTable and frame:GetLootTable()
    local session = frame.GetCurrentSession and frame:GetCurrentSession()
    local entry = lootTable and session and lootTable[session]
    local link = entry and entry.link
    if type(link) ~= "string" then
        return nil
    end
    return tonumber(link:match("item:(%d+)"))
end

local function headerName()
    if Data.HasData() and Data.IsStale() then
        return "BiS (velho)"
    end
    return "BiS"
end

local function stateFor(candidateName)
    if not Data.HasData() then
        return Data.STATE_NO_DATA
    end
    return Data.Lookup(candidateName, currentItemID())
end

function VotingColumn.SetCell(rowFrame, frame, data, cols, row, realrow, column, fShow, table, ...)
    local name = data[realrow] and data[realrow].name
    local state = stateFor(name)
    local color = COLORS[state]
    frame.text:SetText(LABELS[state])
    frame.text:SetTextColor(color[1], color[2], color[3])
    data[realrow].cols[column].value = SORT_RANK[state]
end

function VotingColumn.Sort(st, rowa, rowb, sortbycol)
    local column = st.cols[sortbycol]
    local a, b = st:GetRow(rowa), st:GetRow(rowb)
    if not (a and b) then
        return false
    end
    local rankA, rankB = SORT_RANK[stateFor(a.name)], SORT_RANK[stateFor(b.name)]
    if rankA == rankB then
        if column.sortnext then
            local nextcol = st.cols[column.sortnext]
            if nextcol and not nextcol.sort then
                if nextcol.comparesort then
                    return nextcol.comparesort(st, rowa, rowb, column.sortnext)
                end
                return st:CompareSort(rowa, rowb, column.sortnext)
            end
        end
        return false
    end
    local direction = column.sort or column.defaultsort or 1
    if direction == 1 then
        return rankA < rankB
    end
    return rankA > rankB
end

function VotingColumn.Install(attempt)
    attempt = attempt or 1
    local frame = votingFrame()
    if not frame or not frame.scrollCols then
        if attempt < MAX_RETRIES then
            C_Timer.After(RETRY_SECONDS, function()
                VotingColumn.Install(attempt + 1)
            end)
        end
        return
    end
    if not frame.AddColumn then
        ns.WowTracker:Print("esta versão do RCLootCouncil é antiga e não aceita coluna nova. Atualize o RCLootCouncil.")
        return
    end
    if frame:GetColumnIndex(COL_NAME) then
        return
    end
    frame:AddColumn({
        name = headerName(),
        colName = COL_NAME,
        width = 55,
        align = "CENTER",
        sortnext = "response",
        DoCellUpdate = VotingColumn.SetCell,
        comparesort = VotingColumn.Sort,
    }, "response", "after")
end

function VotingColumn.Refresh()
    local frame = votingFrame()
    if not frame or not frame.GetColumnIndex or not frame:GetColumnIndex(COL_NAME) then
        return
    end
    frame:UpdateColumn(COL_NAME, { colName = COL_NAME, name = headerName() })
    if frame.frame and frame.frame.st and frame.frame.st.Refresh then
        frame.frame.st:Refresh()
    end
end
