local E, L, V, P, G = unpack(StandalonePlates)

--[[
	Database system - handled in Init.lua
	This file contains helper functions for database management
]]

-- Update all systems when profile changes
function E:UpdateAll()
	-- Update references
	self.db = self.data.profile
	self.global = self.data.global
	self.private = StandalonePlatesPrivateDB[self.mynameRealm] or {}
	
	-- Update media system
	self:UpdateMedia()
	
	-- Update modules
	if self.NamePlates and self.NamePlates.Initialized then
		self.NamePlates.db = self.db.nameplates
		self.NamePlates:ConfigureAll()
	end
end

-- Profile management
function E:OnProfileReset()
	-- Called when profile is reset
	ReloadUI()
end

function E:OnProfileChanged()
	-- Called when switching profiles
	self:UpdateAll()
end

function E:OnProfileCopied()
	-- Called when copying profile
	self:UpdateAll()
end
