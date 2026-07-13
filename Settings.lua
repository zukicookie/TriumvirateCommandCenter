local addon = LibStub("AceAddon-3.0"):NewAddon("TCC")
TCCMinimapButton = LibStub("LibDBIcon-1.0", true)

local miniButton = LibStub("LibDataBroker-1.1"):NewDataObject("TCC", {
	type = "data source",
	text = "Triumvirate Command Center",
	icon = "Interface\\Icons\\achievement_pvp_p_14.blp",
	OnClick = function(self, btn)
        if btn == "LeftButton" then
		    TCC:Show()
        end
	end,

	OnTooltipShow = function(tooltip)
		if not tooltip or not tooltip.AddLine then
			return
		end

		tooltip:AddLine("Click to open Triumvirate Command Center", nil, nil, nil, nil)
	end,
})

function addon:OnInitialize()
	self.db = LibStub("AceDB-3.0"):New("TCCMinimapPOS", {
		profile = {
			minimap = {
				hide = false,
			},
		},
	})

	TCCMinimapButton:Register("TCC", miniButton, self.db.profile.minimap)
end
