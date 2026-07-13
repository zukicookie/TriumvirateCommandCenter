TCC = TCC or {}

function AddCheckboxControl(parent, text, checked)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontWhite")
	label:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, -50)
	label:SetText(text)
	
	local checkbox = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
	checkbox:SetPoint("LEFT", label, "RIGHT", 30, -2)
	checkbox:SetChecked(checked)
end

function AddButtonControl(parent, text, command, anchor)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetSize(140, 24)
	button:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -20)
	button:SetText(text)
	button:SetScript("OnClick", function()
		print("Attempting =npcreset on targeted NPC")
		SendChatMessage("=npcreset", "SAY")
	end)
end

local yPos = -15

function AddDropDownControl(parent, labeltext, options, defaultvalue, command)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	label:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yPos)
	label:SetText(labeltext)
	
	local dropdown = CreateFrame("Frame", "TCMDropdown" .. labeltext, parent, "UIDropDownMenuTemplate")
	dropdown:SetPoint("TOPLEFT", parent, "TOPLEFT", 70, yPos + 8)

	UIDropDownMenu_Initialize(dropdown, function(self, level)
		for _, option in ipairs(options) do
			local info = UIDropDownMenu_CreateInfo()
			info.text = option.text
			if option.value then
				info.value = option.value
			else
				info.value = option.text
			end
			
			info.func = function(self)
				UIDropDownMenu_SetSelectedValue(dropdown, self.value)
				SendChatMessage(command .. self.value, "SAY")
			end
			UIDropDownMenu_AddButton(info, level)
		end
	end)

	UIDropDownMenu_SetWidth(dropdown, 100)
	UIDropDownMenu_SetSelectedValue(dropdown, defaultvalue or options[1].value)
	
	yPos = yPos - 30
	
	return label
end

function AddOptionsPanel(name, parent)	
	local optionsPanel = CreateFrame("Frame")
	optionsPanel.name = name
	
	if parent ~= nil then
		optionsPanel.parent = parent
	end
	
	InterfaceOptions_AddCategory(optionsPanel)
	
	return optionsPanel
end

function AddText(parent, name, layer, inherits, point, x, y)
	local fontString = parent:CreateFontString(name, layer, inherits)
	fontString:SetPoint(point, x, y)
	fontString:SetText(name)
end

local eventframe = CreateFrame("Frame")
eventframe:RegisterEvent("CHAT_MSG_SYSTEM")
eventframe:RegisterEvent("PLAYER_LOGIN")

function TryBuildOptionsPanel()
	if xpRate == nil or aoeLoot == nil then
		return
	end
	
	eventframe:UnregisterEvent("CHAT_MSG_SYSTEM")
	
	local configPanel = AddOptionsPanel("Triumvirate Control Center", nil)

	local rateOptions = {
		{ text = "1x", value = 1 },
		{ text = "2x", value = 2 },
		{ text = "3x", value = 3 },
	}
	AddDropDownControl(configPanel, "XP Rate", rateOptions, xpRate, ".xp set ")
	
	local aoelootOptions = {
		{ text = "off" },
		{ text = "on" },
	}
	anchor = AddDropDownControl(configPanel, "AOE Loot", aoelootOptions, aoeLoot, ".aoeloot ")

	AddButtonControl(configPanel, "Reset stuck NPC", "=npcreset", anchor)
end

local function OnSystemMessage(msg)
	local rate = string.match(msg, "%[XP%] Your current XP rate is %s*(%d+).")
	if rate then
		xpRate = tonumber(rate)
		TryBuildOptionsPanel()
		return
	end
	
	local aoeOn = string.match(msg, "AOE Loot is already enabled for your character.")
	if aoeOn then
		aoeLoot = "on"
		TryBuildOptionsPanel()
		return
	end
	
	local aoeOff = string.match(msg, "AOE Loot enabled for your character. Type .aoeloot off to disable it")
	if aoeOff then
		aoeLoot = "off"
		SendChatMessage(".aoeloot off")
		TryBuildOptionsPanel()
		return
	end
end

eventframe:SetScript("OnEvent", function(self, event, ...)
	if event == "PLAYER_LOGIN" then
		SendChatMessage(".xp view", "SAY")
		SendChatMessage(".aoeloot on", "SAY")
	elseif event == "CHAT_MSG_SYSTEM" then
		OnSystemMessage(...)
	end
end)

function TCC:Show()
	InterfaceOptionsFrame_OpenToCategory("Triumvirate Control Center")
end
