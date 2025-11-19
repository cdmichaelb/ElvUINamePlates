local E, L, V, P, G = unpack(StandalonePlates)
local LSM = E.Libs.LSM

--[[
	Media System
	Manages fonts, textures, and colors used by nameplates
]]

-- Register default media with LibSharedMedia
function E:RegisterDefaultMedia()
	-- Fonts
	LSM:Register("font", "PT Sans Narrow", [[Interface\AddOns\StandalonePlates\Media\Fonts\PTSansNarrow.ttf]])
	LSM:Register("font", "Homespun", [[Interface\AddOns\StandalonePlates\Media\Fonts\Homespun.ttf]])
	
	-- Textures
	LSM:Register("statusbar", "SP Norm", [[Interface\AddOns\StandalonePlates\Media\Textures\Norm.tga]])
	LSM:Register("statusbar", "SP Glossy", [[Interface\AddOns\StandalonePlates\Media\Textures\Glossy.tga]])
	LSM:Register("background", "Blank", [[Interface\BUTTONS\WHITE8X8]])
end

-- Update all media references  
function E:UpdateMedia()
	if not self.db or not self.db.general then return end
	
	-- Fonts
	self.media.normFont = LSM:Fetch("font", self.db.general.font or "PT Sans Narrow")
	
	-- Textures
	self.media.blankTex = LSM:Fetch("background", "Blank") or [[Interface\BUTTONS\WHITE8X8]]
	self.media.normTex = LSM:Fetch("statusbar", self.db.general.texture or "SP Norm")
	
	-- Border Color
	local border = self.db.general.bordercolor
	self.media.bordercolor = {border.r, border.g, border.b}
	
	-- Backdrop Color
	self.media.backdropcolor = E:SetColorTable(self.media.backdropcolor, self.db.general.backdropcolor)
	
	-- Backdrop Fade Color
	self.media.backdropfadecolor = E:SetColorTable(self.media.backdropfadecolor, self.db.general.backdropfadecolor)
	
	-- Value Color (used for text/numbers)
	local value = self.db.general.valuecolor
	self.media.hexvaluecolor = self:RGBToHex(value.r, value.g, value.b)
	self.media.rgbvaluecolor = {value.r, value.g, value.b}
end

-- Register media on load
E:RegisterDefaultMedia()
