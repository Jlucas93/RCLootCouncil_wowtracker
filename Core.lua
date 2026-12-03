local _, ns = ...

local addon = LibStub("AceAddon-3.0"):GetAddon("RCLootCouncil")
local WowTracker = addon:NewModule("RCWowTracker", "AceConsole-3.0", "AceEvent-3.0")
ns.WowTracker = WowTracker

local Data = ns.Data

local PREFIX = "|cff4fc3f7WowTracker|r: "

function WowTracker:Print(message)
    print(PREFIX .. message)
end

function WowTracker:OnInitialize()
    RCLootCouncil_WowTrackerDB = RCLootCouncil_WowTrackerDB or {}
    self.db = RCLootCouncil_WowTrackerDB
    Data.Load(self.db)

    self:RegisterChatCommand("wt", "ChatCommand")
    self:RegisterChatCommand("wowtracker", "ChatCommand")

    ns.VotingColumn.Install()
end

function WowTracker:OnEnable()
    if Data.IsStale() then
        self:Print("o BiS importado tem " .. Data.FormatAge(Data.AgeSeconds())
            .. ". Gere um código novo no site e use /wt import.")
    end
end

function WowTracker:ChatCommand(input)
    local command = strtrim((input or ""):lower())
    if command == "import" or command == "importar" then
        ns.Import.Show()
    elseif command == "status" or command == "" then
        self:PrintStatus()
    elseif command == "clear" or command == "limpar" then
        Data.Clear(self.db)
        ns.VotingColumn.Refresh()
        self:Print("BiS apagado deste personagem. A coluna fica em branco até importar de novo.")
    else
        self:Print("comandos: /wt import (colar o código do site), /wt status, /wt clear")
    end
end

function WowTracker:PrintStatus()
    if not Data.HasData() then
        self:Print("nenhum BiS importado. No site, aba BiS da Raid, clique em \"Código do addon\" e use /wt import.")
        return
    end
    local summary = Data.Summary()
    local age = Data.FormatAge(Data.AgeSeconds())
    local line = summary.playerCount .. " personagens, " .. summary.itemCount .. " itens, gerado há " .. age .. "."
    if Data.IsStale() then
        line = line .. " |cffffb74dVelho: gere um código novo no site.|r"
    end
    self:Print(line)
end

function WowTracker:Import(code)
    local ok, err = Data.Import(self.db, code)
    if not ok then
        return false, err
    end
    ns.VotingColumn.Refresh()
    self:PrintStatus()
    return true
end
