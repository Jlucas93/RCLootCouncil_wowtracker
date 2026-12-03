local _, ns = ...

local Import = {}
ns.Import = Import

local AceGUI = LibStub("AceGUI-3.0")

local window = nil

function Import.Show()
    if window then
        window:Show()
        return
    end

    window = AceGUI:Create("Frame")
    window:SetTitle("WowTracker: importar BiS")
    window:SetStatusText("No site: aba BiS da Raid, botão \"Código do addon\", \"Copiar código\".")
    window:SetLayout("Fill")
    window:SetWidth(560)
    window:SetHeight(300)
    window:SetCallback("OnClose", function(widget)
        AceGUI:Release(widget)
        window = nil
    end)

    local box = AceGUI:Create("MultiLineEditBox")
    box:SetLabel("Cole o código aqui (Ctrl+V) e clique em Aceitar")
    box:SetNumLines(10)
    box:SetCallback("OnEnterPressed", function(_, _, text)
        local ok, err = ns.WowTracker:Import(text)
        if ok then
            window:Hide()
        else
            window:SetStatusText("|cffff6b6b" .. err .. "|r")
        end
    end)
    window:AddChild(box)
    box:SetFocus()
end
