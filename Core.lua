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
    Data.Load(self.db, RCLootCouncil_WowTrackerFeed)

    self:RegisterChatCommand("wt", "ChatCommand")
    self:RegisterChatCommand("wowtracker", "ChatCommand")

    ns.VotingColumn.Install()
end

function WowTracker:OnEnable()
    if Data.IsStale() then
        self:Print("o BiS carregado tem " .. Data.FormatAge(Data.AgeSeconds())
            .. ". Atualize pelo app WoWTracker e dê /reload, ou gere um código no site e use /wt import.")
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
        if Data.HasData() then
            self:Print("código colado apagado. Continua valendo o BiS gravado pelo app WoWTracker.")
        else
            self:Print("BiS apagado. A coluna fica em branco até importar de novo.")
        end
    else
        self:Print("comandos: /wt import (colar o código do site), /wt status, /wt clear")
    end
end

function WowTracker:PrintStatus()
    if not Data.HasData() then
        self:Print("nenhum BiS carregado. Ligue a atualização no app WoWTracker, ou copie o código no site (aba BiS da Raid, \"Código do addon\") e use /wt import.")
        return
    end
    local summary = Data.Summary()
    local age = Data.FormatAge(Data.AgeSeconds())
    local origin = Data.Source() == Data.SOURCE_APP and "pelo app" or "código colado"
    local line = summary.playerCount .. " personagens, " .. summary.itemCount .. " itens, gerado há " .. age
        .. " (" .. origin .. ")."
    if Data.IsStale() then
        line = line .. " |cffffb74dVelho: atualize pelo app ou gere um código novo no site.|r"
    end
    self:Print(line)
end

function WowTracker:Import(code)
    local ok, err = Data.Import(self.db, code)
    if not ok then
        return false, err
    end
    ns.VotingColumn.Refresh()
    if Data.Source() == Data.SOURCE_APP then
        self:Print("código guardado, mas o BiS gravado pelo app é mais novo e continua valendo.")
    end
    self:PrintStatus()
    return true
end
