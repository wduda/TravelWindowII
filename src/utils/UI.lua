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
