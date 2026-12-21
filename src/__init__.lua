import "Turbine.Gameplay"
import "Turbine.UI"
import "Turbine.UI.Lotro"
import "TravelWindowII.src.OldTurbineUtil.Class"
import "TravelWindowII.src.SettingsManager"
import "TravelWindowII.src.TravelWindow"
import "TravelWindowII.src.TravelListTab"
import "TravelWindowII.src.TravelGridTab"
import "TravelWindowII.src.TravelCaroTab"
import "TravelWindowII.src.TravelPulldownTab"
import "TravelWindowII.src.TravelMapTab"
import "TravelWindowII.src.IndexedDictionary"
import "TravelWindowII.src.TravelDictionary"
import "TravelWindowII.src.SkillData"
import "TravelWindowII.src.LocaleStrings"
import "TravelWindowII.src.LocaleData"
import "TravelWindowII.src.TravelShortcut"
import "TravelWindowII.src.OptionsWindow"
import "TravelWindowII.src.TravelButton"
import "TravelWindowII.src.SettingsMenu"
import "TravelWindowII.src.OptionsPanel"
import "TravelWindowII.src.ChangelogData"
import "TravelWindowII.src.UpdateNotificationWindow"
import "TravelWindowII.src.MilestoneData"
import "TravelWindowII.src.MilestoneLocation"
import "TravelWindowII.src.MilestoneNames"
import "TravelWindowII.src.MilestoneTracking"
import "TravelWindowII.src.MilestoneStore"
import "TravelWindowII.src.MilestoneWindow"
-- import "TravelWindowII.src.TravelTests";

-- Mini windows use a red square in place of the Classic window's native close button.
function CreateMiniCloseButton(window, title, size)
    size = size or 13
    local button = Turbine.UI.Label()
    button:SetParent(title)
    button:SetSize(size, size)
    button:SetPosition(title:GetWidth() - size - 2, 2)

    local normal = Turbine.UI.Color(0.34, 0, 0)
    local hover = Turbine.UI.Color(0.68, 0, 0)
    button:SetBackColor(normal)
    button.MouseEnter = function() button:SetBackColor(hover) end
    button.MouseLeave = function() button:SetBackColor(normal) end
    button.MouseClick = function() window:SetVisible(false) end
    button:SetVisible(true)
    return button
end

function GetStandardEdges()
    return Turbine.UI.EdgeAttachmentType.Same,
            Turbine.UI.EdgeAttachmentType.Same,
            Turbine.UI.EdgeAttachmentType.Opposite,
            Turbine.UI.EdgeAttachmentType.Opposite
end
