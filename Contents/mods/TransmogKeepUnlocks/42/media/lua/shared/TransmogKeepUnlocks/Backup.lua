-- Pioneer - Transmog keeps its catalogue in the character's mod data, so it dies with the
-- character. This keeps a copy in the world's own mod data, one record per player.

TransmogKeepUnlocks = TransmogKeepUnlocks or {}

local Backup = {}
TransmogKeepUnlocks.Backup = Backup

local TRANSMOG_KEY = "SurvivorTransmog"
local WORLD_KEY = "TransmogKeepUnlocks"

local function subTable(parent, key)
    if type(parent[key]) ~= "table" then
        parent[key] = {}
    end
    return parent[key]
end

local function isEmpty(tbl)
    for _ in pairs(tbl) do
        return false
    end
    return true
end

-- Only ever adds looks: a new character's short list must not shrink the saved one.
local function addEntries(from, to)
    local changed = false
    for key, unlocked in pairs(subTable(from, "entries")) do
        if unlocked == true and not to[key] then
            to[key] = true
            changed = true
        end
    end
    return changed
end

local function addSets(from, to, overwrite)
    local changed = false
    for index, looks in pairs(subTable(from, "sets")) do
        if type(looks) == "table" and not isEmpty(looks) then
            local current = to[index]
            if overwrite or type(current) ~= "table" or isEmpty(current) then
                local copy = {}
                for location, look in pairs(looks) do
                    copy[location] = look
                end
                to[index] = copy
                changed = true
            end
        end
    end
    return changed
end

function Backup.record(name)
    return subTable(ModData.getOrCreate(WORLD_KEY), name)
end

function Backup.capture(player, name)
    local live = player:getModData()[TRANSMOG_KEY]
    if type(live) ~= "table" then return end
    local record = Backup.record(name)
    addEntries(live, subTable(record, "entries"))
    addSets(live, subTable(record, "sets"), true)
end

-- Returns true if the character gained anything. The look remembered for each clothing slot
-- is left out on purpose: restoring it would restyle the new character's clothes unasked.
function Backup.restore(player, record)
    local live = subTable(player:getModData(), TRANSMOG_KEY)
    local gainedEntries = addEntries(record, subTable(live, "entries"))
    local gainedSets = addSets(record, subTable(live, "sets"), false)
    return gainedEntries or gainedSets
end
