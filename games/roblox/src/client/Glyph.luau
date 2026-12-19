-- Normalized geometry, no external assets or font-dependent symbols.
local function glyph(parent,id,color,size)
    local art=Instance.new("Frame")
    art.Name="Icon_"..tostring(id)
    art.AnchorPoint=Vector2.new(.5,.5)
    art.BackgroundTransparency=1
    art.Size=UDim2.fromOffset(size,size)
    art.Position=UDim2.fromScale(.5,.5)
    art.Parent=parent
    local function line(x,y,w,h,angle)
        local f=Instance.new("Frame")
        f.AnchorPoint=Vector2.new(.5,.5)
        f.Position=UDim2.fromScale(x/24,y/24)
        f.Size=UDim2.fromScale(w/24,h/24)
        f.Rotation=angle or 0
        f.BackgroundColor3=color
        f.BorderSizePixel=0
        f.Parent=art
        Instance.new("UICorner",f).CornerRadius=UDim.new(.45,0)
    end
    if id=="wing" then
        line(14,8,21,5,-33);line(13,14,16,4,-29);line(11,19,11,3.5,-22);line(6,15,8,12,-38)
    elseif id=="dive" then
        for _,y in {8,16} do line(8,y,13,4,36);line(16,y,13,4,-36) end
    elseif id=="egg" then
        line(12,12,14,18);line(12,15,16,13);line(12,23,20,1)
    elseif id=="nest" then
        line(12,8,9,11);line(12,14,22,4);line(12,19,16,4)
    elseif id==0 then
        line(10,7,16,3);line(17,5,5,6);line(12,12,21,3);line(12,17,14,3);line(18,19,5,6)
    elseif id==1 then
        for i=0,3 do line(12+math.sin(i*2)*1.6,4+i*5,22-i*5,3.6,-8) end
    elseif id==2 then
        line(8,16,14,14);line(10,9,17,4,-52);line(16,13,16,4,-48);line(16,6,15,3,-45)
    elseif id==3 then
        line(14,6,13,4,-48);line(12,12,14,4,-8);line(10,18,14,4,-48)
        line(5,8,6,2.5);line(19,16,6,2.5)
    end
    return art
end
return glyph
