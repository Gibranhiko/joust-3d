local Players=game:GetService("Players")
local Identity={
    colors={"E49B16","E84A53","9766ED","139F98"},
    marks={"★","♥","◆","▲"},
    names={"Alba","Brasa","Chispa","Brisa"},
}

-- Attach to the existing shadow so distance culling and cleanup follow the rider.
function Identity.tag(parent,i,id)
    local anchor=Instance.new("Attachment")
    anchor.Parent=parent
    local gui=Instance.new("BillboardGui")
    gui.Name="Identity"
    gui.MaxDistance=52
    gui.Size=UDim2.fromOffset(114,21)
    gui.LightInfluence=0
    gui.AlwaysOnTop=false
    gui.Parent=anchor
    local label=Instance.new("Frame")
    label.BackgroundColor3=Color3.fromHex("112341")
    label.BackgroundTransparency=.15
    label.Size=UDim2.fromScale(1,1)
    label.Parent=gui
    Instance.new("UICorner",label).CornerRadius=UDim.new(1,0)
    local badge=Instance.new("TextLabel")
    badge.BackgroundColor3=Color3.fromHex(Identity.colors[i])
    badge.TextColor3=Color3.new(1,1,1)
    badge.Font=Enum.Font.GothamBold
    badge.TextSize=15
    badge.Text=Identity.marks[i]
    badge.Size=UDim2.fromOffset(22,21)
    badge.Parent=label
    Instance.new("UICorner",badge).CornerRadius=UDim.new(1,0)
    local name=Instance.new("TextLabel")
    name.TextColor3=Color3.new(1,1,1)
    name.Font=Enum.Font.GothamBold
    name.TextSize=12
    name.TextTruncate=Enum.TextTruncate.AtEnd
    name.BackgroundTransparency=1
    name.Position=UDim2.fromOffset(23,0)
    name.Size=UDim2.new(1,-26,1,0)
    name.Parent=label
    local owner=id~=0 and Players:GetPlayerByUserId(id)
    name.Text=if id==0 then Identity.names[i].." · BOT" elseif owner then owner.DisplayName else "Jinete "..i
    local retry=0
    return function(a,pos,now)
        if not owner and id~=0 and now>=retry then
            retry=now+1
            owner=Players:GetPlayerByUserId(id)
            if owner then name.Text=owner.DisplayName end
        end
        gui.Enabled=a.defeat==0
        if gui.Enabled then
            anchor.WorldPosition=pos+Vector3.new(0,if a.egg then 3.2 else 5.8,0)
        end
    end
end
return Identity
