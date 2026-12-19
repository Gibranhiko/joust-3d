-- Each touch owns one action until release. Camera gestures start only on free space.
local User=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local zero=Vector2.zero
local key=Enum.KeyCode
local Tap=require(script.Parent.TapDive)
local function point(input)
    return Vector2.new(input.Position.X,input.Position.Y)
end

return function(ui,power,score,hint,press,release,steer,rotate,allowed,onTap)
    local layer=Instance.new("Frame")
    layer.Name="Touch"
    layer.Size=UDim2.fromScale(1,1)
    layer.BackgroundTransparency=1
    layer.Visible=false
    layer.Parent=ui
    local function circle(parent,name,text,color)
        local b=Instance.new("TextLabel")
        b.Name=name
        b.Active=true
        b.AnchorPoint=Vector2.new(.5,.5)
        b.BackgroundColor3=Color3.fromHex(color)
        b.BackgroundTransparency=.16
        b.TextColor3=Color3.new(1,1,1)
        b.Text=text
        b.Font=Enum.Font.GothamBold
        b.TextSize=14
        b.Parent=parent
        Instance.new("UICorner",b).CornerRadius=UDim.new(1,0)
        local line=Instance.new("UIStroke")
        line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        line.Color=Color3.fromHex("D9FAFF")
        line.Thickness=2
        line.Transparency=.38
        line.Parent=b
        return b
    end
    local base=circle(layer,"Move","","10233C")
    base.BackgroundTransparency=.48
    local knob=circle(base,"Stick","","57C7DA")
    knob.Active=false
    knob.Position=UDim2.fromScale(.5,.5)
    knob.Size=UDim2.fromScale(.43,.43)
    local glyph=require(script.Parent.Glyph)
    local white=Color3.fromHex("F4FCFF")
    local function control(name,color,ids)
        local b=circle(layer,name,"",color)
        local icons={}
        for _,id in ids do
            local art=glyph(b,id,white,32)
            art.Visible=false
            icons[id]=art
        end
        local label=Instance.new("TextLabel")
        label.BackgroundTransparency=1
        label.Size=UDim2.fromScale(1,.25)
        label.Position=UDim2.fromScale(0,.63)
        label.Font=Enum.Font.GothamBold
        label.TextColor3=white
        label.TextScaled=true
        label.Parent=b
        local constraint=Instance.new("UITextSizeConstraint",label)
        constraint.MaxTextSize=14
        local last,caption
        return b,function(id,text)
            if last==id and caption==text then return end
            if last then icons[last].Visible=false end
            last,caption=id,text
            label.Text=text
            local art=icons[id]
            art.Position=UDim2.fromScale(.5,if text=="" then .5 else .39)
            local k=if text=="" then .52 else .40
            art.Size=UDim2.fromScale(k,k)
            art.Visible=true
        end
    end
    local flap,wing=control("Flap","087F83",{"wing","egg"})
    local dive,drop=control("Dive","1D365C",{"dive"})
    local action,spell=control("Action","8247B2",{0,1,2,3,"nest"})
    local audio=circle(layer,"Settings","⚙","112341")
    local left=Instance.new("UIScale",power)
    local right=Instance.new("UIScale",score)
    score.AnchorPoint=Vector2.new(1,0)
    score.Position=UDim2.new(1,-14,0,12)
    local function layout()
        local size=ui.AbsoluteSize
        local s=math.clamp(math.min(size.X/760,size.Y/355),.72,1.22)
        local function place(b,x,y,d)
            b.Position=UDim2.new(x<0 and 1 or 0,x*s,y<0 and 1 or 0,y*s)
            b.Size=UDim2.fromOffset(d*s,d*s)
            b.TextSize=math.max(11,math.floor(14*s))
        end
        place(base,94,-88,126)
        place(flap,-75,-72,90)
        place(dive,-167,-58,72)
        place(action,-84,-164,76)
        local scale=math.clamp(size.X/780,.80,1)
        local gearY=math.ceil(12+36*scale)+27
        audio.Position=UDim2.new(1,-34,0,gearY)
        audio.Size=UDim2.fromOffset(44,44)
        if size.Y-202*s<gearY+26 then
            action.Position=UDim2.new(1,-124*s,1,-150*s)
        end
        audio.TextSize=21
        left.Scale,right.Scale=scale,scale
        local width=math.min(408,size.X-298*scale-60)
        hint.Size=UDim2.fromOffset(width,if width<350 then 44 else 38)
        hint.TextWrapped=true
        hint.TextSize=if width<295 then 12 else 15
        hint.Position=UDim2.new(.5,math.floor(15*scale),0,10)
        if width<185 then
            hint.Size=UDim2.new(1,-88,0,42)
            hint.Position=UDim2.new(.5,-21,0,math.ceil(18+67*scale))
        end
    end
    layout()
    ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

    local held={}
    local moving,looking,origin,last
    local start,started,dragging
    local function dragged(p)
        local size=ui.AbsoluteSize
        return Tap.dragged(p.X-start.X,p.Y-start.Y,math.min(size.X,size.Y))
    end
    local function finish(input)
        local pair=held[input]
        if pair then
            release(pair.key)
            pair.button.BackgroundTransparency=.16
            held[input]=nil
        end
        if input==moving then
            moving=nil
            knob.Position=UDim2.fromScale(.5,.5)
            steer(zero)
        elseif input==looking then
            looking=nil
            local p=point(input)
            if input.UserInputState==Enum.UserInputState.End and allowed() and layer.Visible
                and Tap.quick(os.clock()-started,dragging or dragged(p)) then onTap(p) end
        end
    end
    local function reset()
        for input in held do finish(input) end
        if moving then finish(moving) end
        looking=nil
    end
    ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(reset)
    local function bind(button,k)
        button.InputBegan:Connect(function(input)
            if input.UserInputType~=Enum.UserInputType.Touch or not allowed() then return end
            if looking==input then looking=nil end
            for _,pair in held do if pair.button==button then return end end
            held[input]={key=k,button=button}
            button.BackgroundTransparency=0
            press(k)
        end)
    end
    bind(flap,key.Space)
    bind(action,key.F)
    bind(dive,key.ButtonB)
    bind(audio,key.Tab)
    local function beginStick(input)
        if input.UserInputType~=Enum.UserInputType.Touch or moving or not allowed() then return end
        if looking==input then looking=nil end
        moving,origin=input,point(input)
    end
    base.InputBegan:Connect(beginStick)
    knob.InputBegan:Connect(beginStick)
    User.TouchStarted:Connect(function(input,processed)
        if processed or not layer.Visible or looking or not allowed() then return end
        if input~=moving and not held[input] then
            looking,last=input,point(input)
            start,started,dragging=last,os.clock(),false
        end
    end)
    User.TouchMoved:Connect(function(input)
        if input==moving then
            local v=(point(input)-origin)/math.max(1,base.AbsoluteSize.X*.31)
            if v.Magnitude>1 then v=v.Unit end
            if v.Magnitude<.12 then v=zero end
            knob.Position=UDim2.fromScale(.5+v.X*.3,.5+v.Y*.3)
            steer(v)
        elseif input==looking then
            local p=point(input)
            if not dragging and not dragged(p) then return end
            dragging=true
            local d=(p-last)*(3.6/math.max(480,ui.AbsoluteSize.X))
            rotate(-d.X,d.Y)
            last=p
        end
    end)
    User.TouchEnded:Connect(finish)
    if User.TouchEnabled then Gui.TouchControlsEnabled=false end
    local colors={[0]="167275","2163A8","B94C27","915E19"}
    local function update(a,touch,build,empty,learned,ready)
        layer.Visible=touch and a.defeat==0
        if not layer.Visible then return end
        wing(if a.egg then "egg" else "wing",if a.egg then "Brincar" elseif bit32.btest(learned,4) then "" else "Aletear")
        dive.Visible=not a.egg
        action.Visible=not a.egg
        if a.egg then return end
        drop("dive",if bit32.btest(learned,8) then "" else "Picada")
        dive.BackgroundColor3=Color3.fromHex(if ready then "087857" else "1D365C")
        spell(if build then "nest" else a.power,if build then "Nido" elseif bit32.btest(learned,16) then "" else "Poder")
        local blocked=empty or (a.power==2 and a.ground) or a.recovery>0 or a.boost>0 or a.meteor
        action.BackgroundColor3=Color3.fromHex(if build then "91612B" elseif blocked then "465269" else colors[a.power])
        action.UIStroke.Color=Color3.fromHex(if a.primed and not build then "FFE46B" else "D9FAFF")
        action.UIStroke.Thickness=if a.primed and not build then 4 else 2
    end
    return reset,update
end
