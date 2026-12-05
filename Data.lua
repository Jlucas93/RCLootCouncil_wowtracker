-- Leitura do código de importação gerado pelo site (aba BiS da Raid, "Código do addon").
-- Formato: WT1:<geradoEm unix>:<checksum>:Nome-Realm=itemId.SLOT[*],...;Outro-Realm=...
-- O checksum é (s * 31 + byte) mod 16777213 sobre os bytes do corpo, a mesma conta de
-- wow-core-api/src/domain/bis/bis-export.ts. Mudou o formato lá, mude aqui e suba a versão.

local _, ns = ...

local Data = {}
ns.Data = Data

Data.VERSION = "WT1"
Data.SOURCE_PASTED = "PASTED"
Data.SOURCE_APP = "APP"
Data.STALE_AFTER_SECONDS = 7 * 24 * 60 * 60

local CHECKSUM_MODULUS = 16777213

Data.STATE_BIS = "BIS"
Data.STATE_OBTAINED = "OBTAINED"
Data.STATE_NOT_BIS = "NOT_BIS"
Data.STATE_NO_DATA = "NO_DATA"

local players = {}
local generatedAt = nil
local playerCount = 0
local itemCount = 0
local source = nil
local appCode = nil

local function checksum(body)
    local sum = 0
    for i = 1, #body do
        sum = (sum * 31 + string.byte(body, i)) % CHECKSUM_MODULUS
    end
    return sum
end

-- O RCLootCouncil chama o candidato de "Nome-Realm" com o realm sem espaços. Para não
-- depender de detalhe de grafia (hífen, apóstrofo, caixa), as duas pontas passam por aqui.
function Data.NormalizeName(fullName)
    if type(fullName) ~= "string" then
        return nil
    end
    local name, realm = strsplit("-", fullName, 2)
    realm = (realm or ""):gsub("[%s%-']", "")
    return (name .. "-" .. realm):lower()
end

local function parse(code)
    if type(code) ~= "string" then
        return nil, "Código vazio."
    end
    local compact = code:gsub("%s+", "")
    if compact == "" then
        return nil, "Código vazio."
    end

    local version, stamp, sum, body = compact:match("^(WT%d+):(%d+):(%d+):(.*)$")
    if not version then
        return nil, "Isso não parece um código do WowTracker. Copie de novo no site."
    end
    if version ~= Data.VERSION then
        return nil, "Código da versão " .. version .. ". Atualize o addon RCLootCouncil - WowTracker."
    end
    if checksum(body) ~= tonumber(sum) then
        return nil, "O código veio incompleto ou alterado. Copie de novo no site e cole inteiro."
    end

    local parsed = { generatedAt = tonumber(stamp), players = {}, playerCount = 0, itemCount = 0 }
    if body == "" then
        return parsed
    end

    for segment in body:gmatch("[^;]+") do
        local key, items = segment:match("^([^=]+)=(.*)$")
        local normalized = key and Data.NormalizeName(key)
        if not normalized then
            return nil, "Trecho inválido no código: " .. segment
        end
        local entry = { key = key, items = {} }
        for item in items:gmatch("[^,]+") do
            local id, slot, star = item:match("^(%d+)%.([%u%d_]+)(%*?)$")
            if not id then
                return nil, "Item inválido no código: " .. item
            end
            entry.items[tonumber(id)] = { slot = slot, obtained = star == "*" }
            parsed.itemCount = parsed.itemCount + 1
        end
        parsed.players[normalized] = entry
        parsed.playerCount = parsed.playerCount + 1
    end

    return parsed
end

local function apply(parsed, from)
    players = parsed and parsed.players or {}
    generatedAt = parsed and parsed.generatedAt or nil
    playerCount = parsed and parsed.playerCount or 0
    itemCount = parsed and parsed.itemCount or 0
    source = parsed and from or nil
end

local function applyNewest(db)
    local pasted = db.code and parse(db.code) or nil
    local fromApp = appCode and parse(appCode) or nil
    if fromApp and (not pasted or fromApp.generatedAt >= pasted.generatedAt) then
        apply(fromApp, Data.SOURCE_APP)
    else
        apply(pasted, Data.SOURCE_PASTED)
    end
end

-- feed é o texto que o app de Windows grava no addon de dados; entre ele e o código
-- colado vale o gerado mais recentemente.
function Data.Load(db, feed)
    appCode = feed
    applyNewest(db)
end

function Data.Import(db, code)
    local parsed, err = parse(code)
    if not parsed then
        return false, err
    end
    db.code = code:gsub("%s+", "")
    db.importedAt = time()
    applyNewest(db)
    return true
end

function Data.Clear(db)
    db.code = nil
    db.importedAt = nil
    applyNewest(db)
end

function Data.Source()
    return source
end

function Data.HasData()
    return generatedAt ~= nil
end

function Data.Summary()
    return {
        generatedAt = generatedAt,
        playerCount = playerCount,
        itemCount = itemCount,
    }
end

function Data.AgeSeconds()
    if not generatedAt then
        return nil
    end
    return math.max(0, time() - generatedAt)
end

function Data.IsStale()
    local age = Data.AgeSeconds()
    return age ~= nil and age > Data.STALE_AFTER_SECONDS
end

function Data.Lookup(candidateName, itemID)
    local normalized = Data.NormalizeName(candidateName)
    local player = normalized and players[normalized]
    if not player then
        return Data.STATE_NO_DATA
    end
    local item = itemID and player.items[itemID]
    if not item then
        return Data.STATE_NOT_BIS
    end
    if item.obtained then
        return Data.STATE_OBTAINED, item.slot
    end
    return Data.STATE_BIS, item.slot
end

function Data.FormatAge(seconds)
    if not seconds then
        return "—"
    end
    local days = math.floor(seconds / 86400)
    if days >= 1 then
        return days == 1 and "1 dia" or (days .. " dias")
    end
    local hours = math.floor(seconds / 3600)
    if hours >= 1 then
        return hours == 1 and "1 hora" or (hours .. " horas")
    end
    return "menos de 1 hora"
end
