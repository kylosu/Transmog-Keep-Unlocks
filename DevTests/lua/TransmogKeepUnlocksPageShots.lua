-- Captures for the Workshop images: the Transmog window and the new character after a real
-- death, without the mod and with it. Not part of runAll.

require "ZomboidDevTests"

local Wait, Kit = ZomboidDevTests.Wait, ZomboidDevTests.Kit

local X, Y = 10704, 9400 -- open ground in Muldraugh, where the new characters stand
local GRAVE = X - 14 -- where the old ones die, out of the picture
local COLLECTED = {
	"Jacket_Varsity", "Jacket_Sheriff", "Jacket_Police", "Jacket_Ranger", "Jacket_Fireman", "Jacket_Chef",
	"Jacket_LeatherBrown", "Jacket_LeatherBarrelDogs", "Jacket_LeatherIronRodent", "Jacket_LeatherWildRacoons",
	"Jacket_Leather_Punk", "Jacket_ArmyCamoDesert", "Jacket_ArmyCamoGreen", "Jacket_ArmyCamoUrban",
	"Jacket_CoatArmy", "Jacket_HuntingCamo", "Jacket_SheepSkin", "Jacket_HolsteinHide", "Jacket_NavyBlue",
	"Hat_Cowboy", "Hat_Beret", "Hat_Army", "Hat_Beany",
}

local function unlocked()
	local count = 0
	for _ in pairs(SurvivorTransmog.Store.get(getPlayer()).entries) do count = count + 1 end
	return count
end

local function toGrave() return Kit.teleport(GRAVE, Y, 0) end

local function collect(c)
	c.state.start = unlocked()
	for _, name in ipairs(COLLECTED) do getPlayer():getInventory():AddItem("Base." .. name) end
	return Wait.untilTrue(function() return unlocked() >= c.state.start + #COLLECTED end, 20)
end

local function die(c)
	c:check(not c.timedOut, "setup: the clothes unlocked")
	c.state.dead = getPlayer()
	c.state.dead:setGodMod(false)
	c.state.dead:setHealth(0)
	return Wait.untilTrue(function() return ISPostDeathUI.instance[0] ~= nil end, 30)
end

-- The new character gets the same face, so the pair shows one difference.
local function newCharacter(c)
	ISPostDeathUI.instance[0]:removeFromUIManager()
	ISPostDeathUI.instance[0] = nil
	local world = getWorld()
	world:setLuaPosX(X)
	world:setLuaPosY(Y)
	world:setLuaPosZ(0)
	world:setLuaPlayerDesc(c.state.dead:getDescriptor())
	world:getLuaTraits():clear()
	setPlayerMouse(nil)
	return Wait.untilTrue(function() return getPlayer() ~= c.state.dead and not getPlayer():isDead() end, 30)
end

local function dress(c)
	local player = getPlayer()
	c:check(not c.timedOut and player ~= c.state.dead, "setup: a new character took over")
	player:setGodMod(true)
	player:clearWornItems()
	player:getInventory():removeAllItems()
	player:getHumanVisual():copyFrom(c.state.dead:getHumanVisual())
	Kit.wearOutfit()
	Kit.wear("Base.Jacket_Black")
	Kit.wear("Base.Hat_BaseballCap"):getVisual():setTextureChoice(0)
	-- Opens with every new character in debug mode, over the middle of the picture.
	getPlayerInfoPanel(0):setVisible(false)
	player:setDir(IsoDirections.SE)
	player:resetModel()
	setGameSpeed(1)
	for _ = 1, 8 do getCore():doZoomScroll(0, -1) end
	return Wait.seconds(3)
end

local function slot(window, name)
	for _, row in ipairs(window.wornRows) do
		if row.location == name then window:onSlotPicked(row) end
	end
end

local function openWindow()
	local store = SurvivorTransmog.Store.get(getPlayer())
	store.winX, store.winY = 260, 100
	SurvivorTransmogWindow.toggle()
	slot(SurvivorTransmogWindow.instance, "Jacket")
	return Wait.seconds(3)
end

local function pick(window, location, itemType)
	slot(window, location)
	for _, row in ipairs(window.allRows) do
		if row.fullType == itemType then
			window:onLookSelected(row)
			return true
		end
	end
	return false
end

local function closeWindow()
	if SurvivorTransmogWindow.instance then SurvivorTransmogWindow.instance:close() end
	return Wait.seconds(1)
end

ZomboidDevTests.batch {
	id = "page-shots",
	sandbox = { Zombies = 6 },
	spawn = { x = X, y = Y, z = 0 },
	cases = {
		{
			id = "page-shots.without",
			steps = {
				function()
					Kit.replace(TransmogKeepUnlocks.Backup, "restore", function() return false end)
					Kit.replace(TransmogKeepUnlocks.Backup, "capture", function() end)
				end,
				toGrave, collect, die, newCharacter, dress,
				function() return Kit.screenshot("person-without") end,
				openWindow,
				function() return Kit.screenshot("window-without") end,
				closeWindow,
			},
		},
		{
			id = "page-shots.with",
			steps = {
				toGrave, collect, die, newCharacter, dress, openWindow,
				function() return Kit.screenshot("window-with") end,
				function(c)
					local window = SurvivorTransmogWindow.instance
					c:check(pick(window, "Hat", "Base.Hat_Cowboy"), "the hat look is there to pick")
					c:check(pick(window, "Jacket", "Base.Jacket_Sheriff"), "the jacket look is there to pick")
					return Wait.seconds(2)
				end,
				function() return Kit.screenshot("window-picked") end,
				function() SurvivorTransmogWindow.instance:onApply() return Wait.seconds(1) end,
				closeWindow,
				function() getPlayer():setDir(IsoDirections.SE) return Wait.seconds(2) end,
				function() return Kit.screenshot("person-with") end,
			},
		},
	},
}
