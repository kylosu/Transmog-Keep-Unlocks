require "TransmogKeepUnlocks/Backup"

local Backup = TransmogKeepUnlocks.Backup
local MODULE = "TransmogKeepUnlocks"
-- One record per save in single-player, whatever the character is called.
local SOLO_NAME = "singleplayer"

local waitingForServer = false

local function requestRestore(player)
    sendClientCommand(player, MODULE, "restore", {})
end

-- Transmog only tracks the first local player, so this does too.
local function onCreatePlayer(playerIndex, player)
    if playerIndex ~= 0 then return end
    if isClient() then
        waitingForServer = true
        requestRestore(player)
    else
        Backup.restore(player, Backup.record(SOLO_NAME))
    end
end

local function onEveryOneMinute()
    local player = getPlayer()
    if not player then return end
    if not isClient() then
        Backup.capture(player, SOLO_NAME)
    elseif waitingForServer then
        -- The server drops a request that arrives before it knows the new character.
        requestRestore(player)
    end
end

local function onPlayerDeath(player)
    if player ~= getPlayer() then return end
    if isClient() then
        sendClientCommand(player, MODULE, "capture", {})
    else
        Backup.capture(player, SOLO_NAME)
    end
end

local function onServerCommand(module, command, args)
    if module ~= MODULE or command ~= "restore" then return end
    waitingForServer = false
    local player = getPlayer()
    if player and Backup.restore(player, args) then
        player:transmitModData()
    end
end

Events.OnCreatePlayer.Add(onCreatePlayer)
Events.EveryOneMinute.Add(onEveryOneMinute)
Events.OnPlayerDeath.Add(onPlayerDeath)
Events.OnServerCommand.Add(onServerCommand)
