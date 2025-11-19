--[[
~StandalonePlates Addon Engine~

Standalone nameplate addon forked from ElvUI NamePlates
Original Authors: Elv, Bunny
Standalone Port: cdmichaelb

This engine replaces ElvUI's core engine with minimal functionality
needed for nameplates to function independently.
]]

-- Lua functions
local _G, pairs, type, unpack, select = _G, pairs, type, unpack, select
local tinsert, tremove, wipe = tinsert, tremove, wipe
local format, gsub, strjoin = format, gsub, strjoin

-- WoW API
local CreateFrame = CreateFrame
local GetAddOnMetadata = GetAddOnMetadata
local GetLocale = GetLocale
local GetRealmName = GetRealmName
local UnitClass = UnitClass
local UnitLevel = UnitLevel
local UnitFactionGroup = UnitFactionGroup
local UnitName = UnitName
local UnitRace = UnitRace

-- Addon namespace
local AddOnName, Engine = ...
_G.StandalonePlates = Engine

-- Initialize LibStub for library loading
local LibStub = LibStub

-- Create main addon object using AceAddon
local AceAddon = LibStub("AceAddon-3.0")
local AddOn = AceAddon:NewAddon(AddOnName, "AceConsole-3.0", "AceEvent-3.0", "AceTimer-3.0", "AceHook-3.0")

-- Addon structure
AddOn.Libs = {}
AddOn.DF = {profile = {}, global = {}}  -- Defaults
AddOn.privateVars = {profile = {}}      -- Private defaults
AddOn.Options = {type = "group", name = AddOnName, args = {}}

-- Export to engine table (E, L, V, P, G format like ElvUI)
Engine[1] = AddOn                       -- E (Engine)
Engine[2] = {}                          -- L (Locales, populated later)
Engine[3] = AddOn.privateVars.profile   -- V (Private DB)
Engine[4] = AddOn.DF.profile           -- P (Profile DB defaults)
Engine[5] = AddOn.DF.global            -- G (Global DB defaults)

-- Constants
AddOn.title = format("|cff1784d1Standalone|r|cffe5e3e3Plates|r")
AddOn.version = GetAddOnMetadata(AddOnName, "Version") or "1.0.0"
AddOn.myname = UnitName("player")
AddOn.myclass = select(2, UnitClass("player"))
AddOn.mylevel = UnitLevel("player")
AddOn.myrace = select(2, UnitRace("player"))
AddOn.myfaction = UnitFactionGroup("player")
AddOn.myrealm = GetRealmName()
AddOn.mynameRealm = format('%s - %s', AddOn.myname, AddOn.myrealm)

-- Tables
AddOn.media = {}
AddOn.frames = {}
AddOn.texts = {}
AddOn.statusBars = {}
AddOn.callbacks = LibStub("CallbackHandler-1.0"):New(AddOn)

-- Library loading helper
function AddOn:AddLib(name, major, minor)
	if not name then return end
	
	-- If major is table and minor is number, it's already loaded
	if type(major) == "table" and type(minor) == "number" then
		self.Libs[name], self.LibsMinor[name] = major, minor
	else
		-- Load via LibStub
		self.Libs[name] = LibStub(major, minor or true)
	end
end

-- Load essential libraries
AddOn:AddLib("AceDB", "AceDB-3.0")
AddOn:AddLib("ACL", "AceLocale-3.0")
AddOn:AddLib("LSM", "LibSharedMedia-3.0")
AddOn:AddLib("ACH", "LibAceConfigHelper")
AddOn:AddLib("AuraInfo", "LibAuraInfo-1.0", true)

-- oUF reference (loaded before this file)
AddOn.oUF = oUF or _G.oUF

-- Create UIParent (frame everything anchors to)
AddOn.UIParent = CreateFrame("Frame", AddOnName.."Parent", UIParent)
AddOn.UIParent:SetFrameLevel(UIParent:GetFrameLevel())
AddOn.UIParent:SetAllPoints(UIParent)

-- Hidden frame for hiding things
AddOn.HiddenFrame = CreateFrame("Frame")
AddOn.HiddenFrame:Hide()

--[[ 
	Utility Functions (minimal set needed for nameplates)
]]

function AddOn:Print(...)
	(DEFAULT_CHAT_FRAME):AddMessage(strjoin(" ", self.title..":", ...))
end

function AddOn:CopyTable(current, default)
	if type(current) ~= "table" then current = {} end
	
	if type(default) == "table" then
		for option, value in pairs(default) do
			if type(value) == "table" then
				value = self:CopyTable(current[option], value)
			end
			current[option] = value
		end
	end
	
	return current
end

function AddOn:Round(num, decimals)
	decimals = decimals or 0
	local mult = 10 ^ decimals
	return (num >= 0) and (math.floor(num * mult + 0.5) / mult) or (math.ceil(num * mult - 0.5) / mult)
end

-- RGB to Hex conversion
function AddOn:RGBToHex(r, g, b)
	r = r <= 1 and r >= 0 and r or 1
	g = g <= 1 and g >= 0 and g or 1
	b = b <= 1 and b >= 0 and b or 1
	return format("%02x%02x%02x", r * 255, g * 255, b * 255)
end

-- Get color table
function AddOn:GetColorTable(data)
	if not data.r or not data.g or not data.b then
		return {1, 1, 1}
	end
	
	if data.a then
		return {data.r, data.g, data.b, data.a}
	else
		return {data.r, data.g, data.b}
	end
end

-- Set color table
function AddOn:SetColorTable(t, data)
	if not data.r or not data.g or not data.b then
		return t or {1, 1, 1}
	end
	
	if t and type(t) == "table" then
		t[1], t[2], t[3], t[4] = data.r, data.g, data.b, data.a
	else
		t = self:GetColorTable(data)
	end
	
	return t
end

-- UI Scale
AddOn.mult = 1
function AddOn:UIScale(scaleName)
	local scale = UIParent:GetEffectiveScale()
	if scale then
		self.mult = 1 / scale
	end
end

-- Update media (fonts, textures, colors)
function AddOn:UpdateMedia()
	if not self.db.general then return end
	
	local LSM = self.Libs.LSM
	
	-- Fonts
	self.media.normFont = LSM:Fetch("font", self.db.general.font or "PT Sans Narrow")
	
	-- Textures
	self.media.blankTex = LSM:Fetch("background", "Blank") or [[Interface\BUTTONS\WHITE8X8]]
	self.media.normTex = LSM:Fetch("statusbar", self.db.general.texture or "Blizzard")
	
	-- Colors
	local border = self.db.general.bordercolor
	self.media.bordercolor = {border.r, border.g, border.b}
	
	local backdrop = self.db.general.backdropcolor
	self.media.backdropcolor = self:SetColorTable(self.media.backdropcolor, backdrop)
	
	local backdropfade = self.db.general.backdropfadecolor  
	self.media.backdropfadecolor = self:SetColorTable(self.media.backdropfadecolor, backdropfade)
end

--[[
	Database Initialization
]]
function AddOn:InitializeDatabase()
	local AceDB = self.Libs.AceDB
	
	-- Initialize main database
	self.data = AceDB:New("StandalonePlatesDB", self.DF, true)
	self.data.RegisterCallback(self, "OnProfileChanged", "UpdateAll")
	self.data.RegisterCallback(self, "OnProfileCopied", "UpdateAll")
	
	-- Set up references
	self.db = self.data.profile
	self.global = self.data.global
	
	-- Initialize private database (character-specific)
	if not StandalonePlatesPrivateDB then
		StandalonePlatesPrivateDB = {}
	end
	
	local key = self.mynameRealm
	if not StandalonePlatesPrivateDB[key] then
		StandalonePlatesPrivateDB[key] = {}
	end
	
	self.private = StandalonePlatesPrivateDB[key]
	
	-- Copy defaults to private DB
	self:CopyTable(self.private, self.privateVars.profile)
end

--[[
	Module Initialization
]]
function AddOn:OnInitialize()
	-- Initialize database
	self:InitializeDatabase()
	
	-- Set up UI scale
	self:UIScale()
	
	-- Register events
	self:RegisterEvent("PLAYER_LOGIN")
	self:RegisterEvent("UPDATE_FLOATING_CHAT_WINDOWS", "PixelScaleChanged")
end

function AddOn:PLAYER_LOGIN()
	-- Update media after DB is loaded
	self:UpdateMedia()
	
	-- Initialize NamePlates module
	if self.NamePlates then
		self.NamePlates:Initialize()
	end
	
	-- Print load message
	if self.db.general and self.db.general.loginmessage then
		self:Print(format("version %s loaded. Type /sp for options.", self.version))
	end
	
	-- Set up config command
	self:RegisterChatCommand("sp", "ToggleConfig")
	self:RegisterChatCommand("standaloneplates", "ToggleConfig")
end

function AddOn:PixelScaleChanged()
	self:UIScale()
end

function AddOn:UpdateAll()
	-- Called when profile changes
	self.db = self.data.profile
	self.global = self.data.global
	
	-- Update media
	self:UpdateMedia()
	
	-- Update nameplate module
	if self.NamePlates and self.NamePlates.Initialized then
		self.NamePlates.db = self.db.nameplates
		self.NamePlates:ConfigureAll()
	end
end

function AddOn:ToggleConfig()
	-- Open config UI (implemented in Options/Config.lua)
	if self.OpenConfig then
		self:OpenConfig()
	else
		self:Print("Options UI not yet loaded. This will be implemented in Phase 4.")
	end
end

-- Create NamePlates module (actual implementation is in Modules/NamePlates.lua)
AddOn.NamePlates = AddOn:NewModule("NamePlates", "AceHook-3.0", "AceEvent-3.0", "AceTimer-3.0")
