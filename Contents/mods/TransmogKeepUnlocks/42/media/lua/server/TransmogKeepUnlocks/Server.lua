-- Single-player loads this folder too, but there the client file does all the work.
if not isServer() then return end

require "TransmogKeepUnlocks/Backup"

local Backup = TransmogKeepUnlocks.Backup
local MODULE = "TransmogKeepUnlocks"

-- Transmog sends the character's mod data here whenever a look is unlocked, so the server's
-- copy of the player is current.
local function captureEveryone()
    local players = getOnlinePlayers()
    for i = 0, players:size() - 1 do
        local player = players:get(i)
        Backup.capture(player, player:getUsername())
    end
end

local function onClientCommand(module, command, player, args)
    if module ~= MODULE then return end
    if command == "capture" then
        Backup.capture(player, player:getUsername())
    elseif command == "restore" then
        -- Always answer, even with nothing saved, so the client stops asking.
        sendServerCommand(player, MODULE, "restore", Backup.record(player:getUsername()))
    end
end

Events.EveryOneMinute.Add(captureEveryone)
Events.OnClientCommand.Add(onClientCommand)
