-- In-game tests for Transmog Keep Unlocks: a real death, then a real new character.

require "ZomboidDevTests"

local Wait, Kit = ZomboidDevTests.Wait, ZomboidDevTests.Kit

local X, Y = 10695, 9383 -- a starting house in Muldraugh
local FIRST, LAST = "Base.Jacket_Police", "Base.Hat_Cowboy"
local OUTFIT = { Jacket = "Base.Jacket_Police|0|-1" }

local function store() return SurvivorTransmog.Store.get(getPlayer()) end

local function hasLook(itemType)
	for key in pairs(store().entries) do
		if string.sub(key, 1, #itemType + 1) == itemType .. "|" then return true end
	end
	return false
end

local function carries(itemType)
	return getPlayer():getInventory():getItemCountRecurse(itemType) > 0
end

-- Not Kit.give: its cleanup would look for the item on a character who is gone.
local function pickUp(itemType)
	return function()
		getPlayer():getInventory():AddItem(itemType)
		return Wait.untilTrue(function() return hasLook(itemType) end, 20)
	end
end

local function die(c)
	c.state.dead = getPlayer()
	c.state.dead:setGodMod(false)
	c.state.dead:setHealth(0)
	return Wait.untilTrue(function() return ISPostDeathUI.instance[0] ~= nil end, 30)
end

-- What the game's own character creation does once the player accepts.
local function newCharacter(c)
	c:check(not c.timedOut and c.state.dead:isDead(), "setup: the character died")
	ISPostDeathUI.instance[0]:removeFromUIManager()
	ISPostDeathUI.instance[0] = nil
	local world = getWorld()
	world:setLuaPosX(X)
	world:setLuaPosY(Y)
	world:setLuaPosZ(0)
	world:setLuaPlayerDesc(SurvivorFactory.CreateSurvivor())
	world:getLuaTraits():clear()
	setPlayerMouse(nil)
	return Wait.untilTrue(function()
		return getPlayer() ~= c.state.dead and not getPlayer():isDead()
	end, 30)
end

local function arrived(c)
	c:check(not c.timedOut and getPlayer() ~= c.state.dead, "setup: a new character took over")
	getPlayer():setGodMod(true)
	setGameSpeed(1)
	c:check(not carries(FIRST) and not carries(LAST), "setup: the new character has none of the clothes")
end

ZomboidDevTests.batch {
	id = "death",
	sandbox = { Zombies = 6 },
	spawn = { x = X, y = Y, z = 0 },
	cases = {
		{
			-- Shows that the looks really are lost without the mod, so the next case means something.
			id = "death.lost-without-the-mod",
			steps = {
				function()
					Kit.replace(TransmogKeepUnlocks.Backup, "restore", function() return false end)
					Kit.replace(TransmogKeepUnlocks.Backup, "capture", function() end)
				end,
				pickUp(FIRST),
				function(c)
					c:check(hasLook(FIRST), "setup: picking the jacket up unlocked it")
					return die(c)
				end,
				newCharacter,
				arrived,
				function(c) c:check(not hasLook(FIRST), "without the mod, the jacket look is gone") end,
			},
		},
		{
			id = "death.looks-and-outfits-carry-over",
			steps = {
				function(c) c:check(not hasLook(FIRST) and not hasLook(LAST), "setup: nothing unlocked yet") end,
				pickUp(FIRST),
				function(c)
					c:check(hasLook(FIRST), "setup: the jacket unlocked")
					SurvivorTransmog.Sets.put(store(), 2, OUTFIT)
					SurvivorTransmog.Slots.remember(store(), "Jacket", OUTFIT.Jacket)
				end,
				pickUp(LAST),
				function(c)
					c:check(hasLook(LAST), "setup: the hat unlocked just before death")
					return die(c)
				end,
				newCharacter,
				arrived,
				function(c)
					c:check(hasLook(FIRST), "the jacket look carried over")
					c:check(hasLook(LAST), "the look unlocked just before death carried over")
					c:equal(OUTFIT.Jacket, SurvivorTransmog.Sets.get(store(), 2).Jacket, "saved outfit 2 carried over")
					c:check(SurvivorTransmog.Slots.get(store(), "Jacket") == nil, "the worn look did not carry over")
				end,
			},
		},
		{
			id = "death.second-death",
			steps = {
				die,
				newCharacter,
				arrived,
				function(c)
					c:check(hasLook(FIRST) and hasLook(LAST), "both looks survive a second death")
					c:equal(OUTFIT.Jacket, SurvivorTransmog.Sets.get(store(), 2).Jacket, "so does the saved outfit")
				end,
			},
		},
	},
}
