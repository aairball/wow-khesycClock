--declarations
	local addon = ...;
	local addonTitle = C_AddOns.GetAddOnMetadata(addon, "Title");

--Create the Blizzard addon option frame
	local panel = CreateFrame("Frame", addonTitle .. "BlizzOptions");
	panel.name = addonTitle;
	local category, _ = Settings.RegisterCanvasLayoutCategory(panel, addonTitle);
	Settings.RegisterCategory(category);

	local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge");
	fs:SetPoint("TOPLEFT", 10, -15);
	fs:SetJustifyH("LEFT");
	fs:SetJustifyV("TOP");
	fs:SetText(addonTitle);

	local st = panel:CreateFontString(nil, "OVERLAY", "SystemFont_Outline");
	st:SetPoint("TOPLEFT", 10, -48);
	st:SetPoint("BOTTOMRIGHT", panel, "TOPRIGHT", 10, -80);
	st:SetJustifyH("LEFT");
	st:SetJustifyV("TOP");
	st:SetText("Please consider supporting this and our other projects at www.khesyc.com via Patreon at www.patreon.com/khesyc or Venmo at @khesyc-llc.");

function KhesycClockAddSetting(style, name, offsetX, offsetY, title, tooltip)
	if (style == "CheckButton") then
		local chkSetting = CreateFrame("CheckButton", name, panel, "ChatConfigCheckButtonTemplate");
		chkSetting:SetPoint("TOPLEFT", offsetX, offsetY);
		chkSetting.tooltip = tooltip;
		local lblSetting = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal");
		lblSetting:SetPoint("TOPLEFT", offsetX + 25, offsetY - 5);
		lblSetting:SetJustifyH("LEFT");
		lblSetting:SetJustifyV("TOP");
		lblSetting:SetText(title);
		return chkSetting;
	elseif (style == "TextBox") then
		local ebSetting = CreateFrame("EditBox", name, panel, "InputBoxTemplate");
		ebSetting:SetPoint("TOPLEFT", offsetX, offsetY);
		ebSetting:SetSize(200, 25);
		ebSetting:SetFontObject("ChatFontNormal");
		ebSetting:SetFrameStrata("DIALOG");
		ebSetting.tooltip = tooltip;
		ebSetting:SetAutoFocus(false);
		return ebSetting;
	end
end

--settings assets
	local chkShowClock = KhesycClockAddSetting("CheckButton", "kc_chkShowClock", 10, -85, "Add Clock?", "Add clock to Khes'yc Clock UI?");
	chkShowClock:SetScript("OnClick", function(self)
		kc_showClock = chkShowClock:GetChecked();
	end)

	local chkUseMilitary = KhesycClockAddSetting("CheckButton", "kc_chkUseMilitary", 35, -110, "Use 24-Hour time?", "Use 24-Hour time format for Khes'yc Clock UI?");
	chkUseMilitary:SetScript("OnClick", function(self)
		kc_useMilitary = chkUseMilitary:GetChecked();
	end)

	local chkShowTimer = KhesycClockAddSetting("CheckButton", "kc_chkShowTimer", 10, -135, "Show Combat Timer?", "Add combat timer to Khes'yc Clock UI?");
	chkShowTimer:SetScript("OnClick", function(self)
		kc_showTimer = chkShowTimer:GetChecked();
	end)

	local chkTimerInCombat = KhesycClockAddSetting("CheckButton", "kc_chkTimerInCombat", 35, -160, "Show Only in Combat?", "Show combat timer only when in combat?");
	chkTimerInCombat:SetScript("OnClick", function(self)
		kc_showTimerInCombat = chkTimerInCombat:GetChecked();
	end)

	local chkPlayMusic = KhesycClockAddSetting("CheckButton", "kc_chkPlayMusic", 10, -185, "Play Flight Music?", "Play music while flying in combat?");
	chkPlayMusic:SetScript("OnClick", function(self)
		kc_playMusic = chkPlayMusic:GetChecked();
	end)

	local ebSoundFile = KhesycClockAddSetting("TextBox", "kc_ebSoundFile", 35, -210, "Sound File:", "Sound File to Play when Flying in Combat");
	ebSoundFile:SetScript("OnEnterPressed", function(self)
		self:ClearFocus();
	end)
	ebSoundFile:SetScript("OnEditFocusLost", function(self)
		kc_soundFile = ebSoundFile:GetText();
	end)
	ebSoundFile:SetScript("OnShow", function(self)
		self:SetCursorPosition(0);
	end)
	local lblSoundNotice = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	lblSoundNotice:SetPoint("TOPLEFT", 35, -235);
	lblSoundNotice:SetJustifyH("LEFT");
	lblSoundNotice:SetJustifyV("TOP");
	lblSoundNotice:SetText("You can add any sound file to the /addons/Khesyc_Clock/audio folder, then input the file name here.");

function KhesycClockInitSettings()
	if (kc_showClock == nil) then kc_showClock = 1 end
	if (kc_useMilitary == nil) then kc_useMilitary = 0 end
	if (kc_showTimer == nil) then kc_showTimer = 1 end
	if (kc_showTimerInCombat == nil) then kc_showTimerInCombat = 1 end
	if (kc_playMusic == nil) then kc_playMusic = 0 end
	if (kc_soundFile == nil) then kc_soundFile = "" end

	chkShowClock:SetChecked(kc_showClock);
	chkUseMilitary:SetChecked(kc_useMilitary);
	chkShowTimer:SetChecked(kc_showTimer);
	chkTimerInCombat:SetChecked(kc_showTimerInCombat);
	chkPlayMusic:SetChecked(kc_playMusic);
	ebSoundFile:SetText(kc_soundFile);
end