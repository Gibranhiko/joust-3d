-- A single pending egg. The server compares the signed serial with its latest capture.
return function(ui,icons,names,tones,actions)
    local serial,pending,demo,started,initialUses
    local revealAt=0
    local function choose(change,id)
        if not serial or serial~=id or os.clock()<revealAt then return false end
        pending=if change then serial else -serial
        return true
    end
    local function button(change)
        local b=Instance.new("TextButton")
        b.Name=if change then "Cambiar" else "Conservar"
        b.AnchorPoint=Vector2.new(if change then 0 else 1,0)
        b.Size=UDim2.fromOffset(134,48)
        b.BackgroundColor3=Color3.fromHex("112341")
        b.Text=""
        b.Visible=false
        b.Selectable=false
        b.ZIndex=5
        b.Parent=ui
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,12)
        local label=Instance.new("TextLabel")
        label.BackgroundTransparency=1
        label.Position=UDim2.fromOffset(32,0)
        label.Size=UDim2.new(1,-36,1,0)
        label.TextColor3=Color3.new(1,1,1)
        label.Font=Enum.Font.GothamBold
        label.TextSize=14
        label.ZIndex=6
        label.Parent=b
        local line=Instance.new("UIStroke",b)
        line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        line.Thickness=1.5
        local art={}
        for i=1,3 do
            local icon=icons[i]:Clone()
            icon.Visible=false
            icon.AnchorPoint=Vector2.new(.5,.5)
            icon.Position=UDim2.fromOffset(17,23)
            icon.ZIndex=6
            for _,pixel in icon:GetChildren() do if pixel:IsA('GuiObject') then pixel.ZIndex=7 end end
            icon.Parent=b
            art[i]=icon
        end
        local pressed,previous
        b.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
                pressed=serial
            end
        end)
        b.Activated:Connect(function()
            if demo then demo=nil else choose(change,pressed) end
        end)
        return b,function(id,text)
            if previous~=id then
                if previous then art[previous].Visible=false end
                previous=id
                art[id].Visible=true
                line.Color=tones[id]
            end
            if label.Text~=text then label.Text=text end
            return art[id]
        end
    end
    local left,keep=button(false)
    local right,swap=button(true)
    local function change(a,old,now)
        if a.offer>0 or a.egg or a.defeat>0 then demo=nil end
        if old and old.offer>0 and old.power>0 and not a.egg and a.power==old.offer and a.power~=old.power and bit32.band(old.discovered,2^(a.power-1))==0 then
            demo,started,initialUses=a.power,now,a.casts
        end
        local nextId=if a.offer>0 and a.defeat==0 and not a.egg then a.reward else nil
        if serial~=nextId then pending=nil end
        if old and a.reward>old.reward and nextId then revealAt=now+.12 end
        serial=nextId
    end
    local function draw(a,now,touch,pad,menu)
        if demo and (a.casts>initialUses or a.power~=demo or now-started>=2.4) then demo=nil end
        local show=not menu and serial~=nil and now>=revealAt
        local urgent=a.wet>0 or a.heat>0 or a.stun>0 or a.gateTime>0
        left.Visible=show
        right.Visible=show or (not menu and not urgent and demo~=nil)
        if not right.Visible then return end
        local width=ui.AbsoluteSize.X
        -- Keep both hit areas still if a hazard appears under a resting thumb.
        local y=if width<468 then 122 elseif width<620 then 76 else 60
        if show then
            left.Position=UDim2.new(.5,-4,0,y)
            right.Position=UDim2.new(.5,4,0,y)
            right.Size=left.Size
            local l,r=if touch then "" elseif pad then "\nLB" else "\nR",if touch then "" elseif pad then "\nY" else "\nQ"
            keep(a.power,names[a.power]..l)
            local icon=swap(a.offer,names[a.offer]..r)
            icon.Position=UDim2.fromOffset(17,23)
        else
            right.Size=UDim2.fromOffset(224,48)
            right.Position=UDim2.new(.5,-112,0,y)
            local icon=swap(demo,names[demo].."  ·  "..(if touch then "Poder" elseif pad then "X" else "F").."\n"..actions[demo])
            local t=((now-started)%1.2)/1.2
            icon.Position=if demo==1 then UDim2.fromOffset(20,33-23*t) elseif demo==2 then UDim2.fromOffset(20,10+24*t*t) else UDim2.fromOffset(10+20*t,22)
        end
    end
    return {demo=function() return demo~=nil end,paused=function(now) return now<revealAt and serial~=nil end,draw=draw,change=change,accept=function() return choose(true,serial) end,
        keep=function() return choose(false,serial) end,
        take=function() local n=pending;pending=nil;return n end,
        clear=function() pending=nil;left.Visible=false;right.Visible=false end}
end
