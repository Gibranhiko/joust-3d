-- Reuse the same three stars across hits.
return function(anchor)
    local gui=Instance.new("BillboardGui")
    gui.Name="Mareo"
    gui.Size=UDim2.fromScale(3.5,1.4)
    gui.MaxDistance=75
    gui.Enabled=false
    gui.Parent=anchor
    local stars={}
    for i=1,3 do
        local s=Instance.new("TextLabel")
        s.BackgroundTransparency=1
        s.AnchorPoint=Vector2.new(.5,.5)
        s.Size=UDim2.fromScale(.28,.7)
        s.Font=Enum.Font.GothamBlack
        s.Text="★"
        s.TextScaled=true
        s.TextColor3=Color3.fromHex("FFE447")
        s.TextStrokeColor3=Color3.fromHex("8B480B")
        s.TextStrokeTransparency=.12
        s.Parent=gui
        stars[i]=s
    end
    return function(active,height,now)
        if gui.Enabled~=active then gui.Enabled=active end
        if not active then return end
        gui.StudsOffsetWorldSpace=Vector3.new(0,height,0)
        for i,s in stars do
            local angle=now*10+i*2*math.pi/3
            s.Position=UDim2.fromScale(.5+.36*math.cos(angle),.5+.19*math.sin(angle))
            s.Rotation=25*math.sin(angle*2)
        end
    end
end
