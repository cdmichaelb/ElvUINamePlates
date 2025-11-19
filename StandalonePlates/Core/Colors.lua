local E, L, V, P, G = unpack(StandalonePlates)

--[[
	Color System
	Manages color tables and class colors used by nameplates  
]]

-- Set up class colors (WoW 3.3.5 RAID_CLASS_COLORS)
local classColors = RAID_CLASS_COLORS or {}

-- Reaction colors (hostile, neutral, friendly)
E.Reaction Colors = {
	[1] = {r = 0.78, g = 0.25, b = 0.25}, -- Hostile
	[2] = {r = 0.78, g = 0.25, b = 0.25}, -- Hostile
	[3] = {r = 0.78, g = 0.25, b = 0.25}, -- Unfriendly
	[4] = {r = 0.85, g = 0.77, b = 0.36}, -- Neutral
	[5] = {r = 0.29, g = 0.68, b = 0.30}, -- Friendly
	[6] = {r = 0.29, g = 0.68, b = 0.30}, -- Friendly
	[7] = {r = 0.29, g = 0.68, b = 0.30}, -- Honored
	[8] = {r = 0.29, g = 0.68, b = 0.30}, -- Revered
}

-- Get class color
function E:ClassColor(class, useCache)
	class = class or self.myclass
	local color = classColors[class]
	
	if color then
		return color.r, color.g, color.b
	else
		return 1, 1, 1
	end
end

-- Get reaction color
function E:GetReactionColor(reaction)
	reaction = reaction or 4
	local color = E.ReactionColors[reaction]
	
	if color then
		return color.r, color.g, color.b
	else
		return 0.85, 0.77, 0.36 -- neutral
	end
end

-- Hex color from class
function E:ClassColorHex(class)
	local r, g, b = self:ClassColor(class)
	return self:RGBToHex(r, g, b)
end
