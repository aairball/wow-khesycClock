-- ****************************************************************************************************
-- Change Log:
-- Version 1.1.261013
-- 
-- 2026-10-13
-- Updated interface number for 12.1.5
--
-- 2026-07-17
-- Added label to settings to explain the sound file path
--
-- 2026-07-07
-- Updated interface number (finally)
-- Added "combat music while flying" option for Teanshin and Jenna (this is an opt-in feature!)
--
-- 2026-01-20
-- Updated interface number for Midnight!
--
-- 2025-12-21
-- Initial build. Replaces Batle Timer that I made for Mighty and adds standard clock function for Nori
-- ****************************************************************************************************

--slash commands
SLASH_KHESYCCLOCK1 = "/kc";
SlashCmdList["KHESYCCLOCK"] = function(msg)
	if (msg == "reset") then
		kb_xOffset = 0;
		kb_yOffset = 0;
		ReloadUI();

	elseif (msg == "play") then
		KhesycClockPlayAudio();

	elseif (msg == "stop") then
		KhesycClockStopAudio();

	else
		KhesycClockRedrawDisplay();
	end
end

--declarations
local addon = ...;
local addonTitle = C_AddOns.GetAddOnMetadata(addon, "Title");
local addonVersion = C_AddOns.GetAddOnMetadata(addon, "Version");
local combatTime = GetTime();
local isPlaying = false;

--Create event handler frame
local kc_Event = CreateFrame("frame", "kc_Event");
kc_Event:RegisterEvent("VARIABLES_LOADED");

kc_Event:SetScript("OnEvent", function(self, event, ...)
	if (event == "VARIABLES_LOADED") then
		if (kc_xOffset == nil) then kc_xOffset = 0 end
		if (kc_yOffset == nil) then kc_yOffset = 0 end
		KhesycClockInit();
	end
end);

local timeElapsed = 0;
kc_Event:SetScript("OnUpdate", function(self, elapsed)
	timeElapsed = timeElapsed + elapsed;
	if timeElapsed > 0.5 then
		timeElapsed = 0;
		KhesycClockRedrawDisplay();
	end
end)

--Create display frame
local kc_Display = CreateFrame("Frame", nil, UIParent);
kc_Display:SetFrameStrata("BACKGROUND");
kc_Display:SetHeight(40);
kc_Display:SetWidth(100);

--make the display frame movable...
kc_Display:SetMovable(true);
kc_Display:EnableMouse(true);
kc_Display:RegisterForDrag("LeftButton");
kc_Display:SetScript("OnDragStart", function(self)
	self:StartMoving();
end);
kc_Display:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing();
	kc_xOffset = self:GetLeft();
	kc_yOffset = self:GetBottom();
end);

--apply display texture
local t = kc_Display:CreateTexture(nil, "BACKGROUND");
t:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background");
t:SetAllPoints(kc_Display);
kc_Display.Texture = t;

kc_Clock = kc_Display:CreateFontString(nil, "BACKGROUND", "GameFontNormal");
kc_Clock:SetJustifyH("LEFT");
kc_Clock:SetPoint("CENTER", 0, 0);
kc_Clock:SetText(date("00:00 AA"));
kc_Clock:SetFont("Fonts\\FRIZQT__.TTF", 16);
kc_Clock:SetTextColor(1, 1, 1);

kc_Timer = kc_Display:CreateFontString(nil, "BACKGROUND", "GameFontNormal");
kc_Timer:SetJustifyH("LEFT");
kc_Timer:SetPoint("CENTER", 0, 0);
kc_Timer:SetText(date("00:00"));
kc_Timer:SetFont("Fonts\\FRIZQT__.TTF", 16);
kc_Timer:SetTextColor(1, 1, 1);

--Initialize
function KhesycClockInit()
	KhesycClockInitSettings();
	--apply display position
	local anchor = "BOTTOMLEFT";
	if (kc_xOffset == 0 and kc_yOffset == 0) then anchor = "CENTER" end
	kc_Display:SetPoint(anchor, kc_xOffset, kc_yOffset);
end

--Make it work
function KhesycClockRedrawDisplay()
	if (UnitAffectingCombat("player") == false) then combatTime = GetTime() end
	if (kc_showClock and kc_showTimer and (kc_showTimerInCombat == false or UnitAffectingCombat("player"))) then
		kc_Display:SetHeight(70);
		kc_Clock:SetPoint("CENTER", 0, 15);
		kc_Timer:SetPoint("CENTER", 0, -15);
	else
		kc_Display:SetHeight(40);
		kc_Clock:SetPoint("CENTER", 0, 0);
		kc_Timer:SetPoint("CENTER", 0, 0);
	end

	if (kc_showClock or kc_showTimer) then
		kc_Display:Show();
		if (kc_showClock) then
			kc_Clock:SetText(date("%I:%M %p"));
			kc_Clock:Show();
		else
			kc_Clock:Hide();
			if (kc_showTimer == false or (kc_showTimerInCombat and UnitAffectingCombat("player") == false)) then
				kc_Display:Hide();
			end
		end
		if (kc_showTimer and (kc_showTimerInCombat == false or UnitAffectingCombat("player"))) then
			local combatTimeDisplay = "00:00";
			if (UnitAffectingCombat("player")) then
				local combatTimeMin = math.floor((GetTime() - combatTime) / 60);
				local combatTimeSec = math.floor(GetTime() - combatTime) % 60;
				
				if (combatTimeMin < 10) then
					combatTimeDisplay = "0";
				else
					combatTimeDisplay = "";
				end
				combatTimeDisplay = combatTimeDisplay .. combatTimeMin .. ":";

				if (combatTimeSec < 10) then combatTimeDisplay = combatTimeDisplay .. "0" end
				combatTimeDisplay = combatTimeDisplay .. combatTimeSec;
			end;
			kc_Timer:SetText(combatTimeDisplay)
			kc_Timer:Show();
		else
			kc_Timer:Hide();
		end
	else
		kc_Display:Hide();
	end

	if (UnitAffectingCombat("player") and IsFlying() and kc_playMusic) then
		KhesycClockPlayAudio();
	else
		KhesycClockStopAudio();
	end
end

--Play Music
function KhesycClockPlayAudio()
	if (not isPlaying) then
		PlayMusic("Interface\\AddOns\\Khesyc_Clock\\Audio\\" .. kc_soundFile);
		isPlaying = true;
	end
end

function KhesycClockStopAudio()
	if (isPlaying) then
		StopMusic();
		isPlaying = false;
	end
end