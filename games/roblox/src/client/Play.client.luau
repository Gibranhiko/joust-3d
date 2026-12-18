local Players=game:GetService("Players")
local User=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Storage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
-- Leave system navigation intact. These two overlays share the game's HUD corners.
local starter=game:GetService("StarterGui")
starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
local Scene=require(script.Parent:WaitForChild("Scene"))
local Sim=require(Storage:WaitForChild("Eggbound"):WaitForChild("Simulation"))
local remote=Storage:WaitForChild("Flight")
local V,CF,rot=Vector3.new,CFrame.new,CFrame.Angles
local angle=function(n) return math.atan2(math.sin(n),math.cos(n)) end
local green=Color3.fromHex("6EFFD3")
local gold=Color3.fromHex("FFDB6B")
local function panel(parent,x,y,width,height,text,size)
    local label=Instance.new("TextLabel")
    label.BackgroundColor3=Color3.fromHex("112341")
    label.BackgroundTransparency=.12
    label.Size=UDim2.fromOffset(width,height)
    label.TextColor3=Color3.new(1,1,1)
    label.TextSize=size
    label.Text=text
    label.Font=Enum.Font.GothamBold
    label.Position=UDim2.new(x<0 and 1 or 0,x,y<0 and 1 or 0,y)
    label.Parent=parent
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,12)
    corner.Parent=label
    return label
end
local ui=Instance.new("ScreenGui")
ui.Name="Eggbound"
ui.ResetOnSpawn=false
ui.Parent=player:WaitForChild("PlayerGui")
local power=panel(ui,14,10,237,90,"",14)
local title=panel(power,36,4,161,23,"",15)
title.BackgroundTransparency=1
title.TextXAlignment=Enum.TextXAlignment.Left
local function gauge(y,label,color)
    local caption=panel(power,10,y,53,16,label,11)
    caption.BackgroundTransparency=1
    caption.TextXAlignment=Enum.TextXAlignment.Left
    local rail=panel(power,59,y+4,133,8,"",10)
    rail.BackgroundColor3=Color3.fromHex("42546B")
    local bar=panel(rail,0,0,133,8,"",10)
    bar.BackgroundColor3=color
    bar.BackgroundTransparency=0
    local value=panel(power,194,y,36,16,"",12)
    value.BackgroundTransparency=1
    value.TextColor3=color
    return function(amount)
        bar.Size=UDim2.fromScale(math.clamp(amount/100,0,1),1)
        value.Text=tostring(math.floor(amount))
    end
end
local flight=gauge(29,"VUELO",green)
local reserve=gauge(47,"PODER",Color3.fromHex("68CFFF"))
local detail=panel(power,9,65,219,19,"",12)
detail.BackgroundTransparency=1
detail.TextColor3=gold
local dots={}
for i=1,12 do
    local angle=i*math.pi/6
    dots[i]=panel(power,211+10*math.sin(angle),13-10*math.cos(angle),4,4,"",10)
    dots[i].BackgroundTransparency=0
    dots[i].BackgroundColor3=Color3.fromHex("43546C")
end
local function sound(file,speed,volume)
    local voice=Instance.new("Sound")
    voice.SoundId="rbxasset://sounds/"..file
    voice.PlaybackSpeed=speed
    voice.Volume=volume
    voice.Parent=ui
    return voice
end
local rise=sound("volume_slider.ogg",1,.13)
local ready=sound("volume_slider.ogg",2,.38)
local chime=sound("volume_slider.ogg",1.55,.32)
local cast=sound("action_jump.mp3",1.7,.22)
local lastStep=0
local score=panel(ui,-181,12,165,42,"",17)
score.TextColor3=gold
-- Studio only. Measure the active play window without opening the profiler.
if Run:IsStudio() then
    local meter=panel(ui,-181,60,165,26,"",13)
    meter.Visible=false
    local connection
    User.InputBegan:Connect(function(input,processed)
        if processed or input.KeyCode~=Enum.KeyCode.P then return end
        if connection then
            connection:Disconnect()
            connection=nil
            meter.Visible=false
            return
        end
        local frames,elapsed=0,0
        local samples,duration={},0
        meter.Visible=true
        meter.Text="Midiendo…"
        connection=Run.RenderStepped:Connect(function(dt)
            -- Aggregate only frame intervals while the Studio meter is visible.
            duration+=dt
            table.insert(samples,dt)
            if duration>=30 then
                table.sort(samples)
                print(string.format("Eggbound | %.1f s | %.1f FPS | p95 %.1f ms",
                    duration,#samples/duration,samples[math.ceil(#samples*.95)]*1000))
                table.clear(samples)
                duration=0
            end
            frames+=1
            elapsed+=dt
            if elapsed>=1 then
                meter.Text=string.format("%.0f FPS · %.1f ms",frames/elapsed,elapsed*1000/frames)
                frames,elapsed=0,0
            end
        end)
    end)
end
local hint=panel(ui,0,84,408,38,"",15)
hint.AnchorPoint=Vector2.new(.5,0)
hint.Position=UDim2.new(.5,0,0,10)
local names={[0]="Viento","Tornado","Meteorito","Dash"}
local tones={[0]=green,Color3.fromHex("59FFF7"),Color3.fromHex("FF9862"),gold}
-- Pixel silhouettes avoid missing font glyphs on gamepads and mobile.
local shapes={
    [0]={"00110","00001","11110","00001","01110"},
    {"11111","01111","11110","00110","00100"},
    {"10001","10110","11111","11111","01110"},
    {"00111","01110","11111","00110","01100"},
}
local icons={}
for id,rows in shapes do
    local icon=panel(power,11,8,15,15,"",10)
    icon.BackgroundTransparency=1
    icons[id]=icon
    for y,row in rows do
        for x=1,5 do
            if row:sub(x,x)=="1" then
                local pixel=Instance.new("Frame")
                pixel.BorderSizePixel=0
                pixel.Size=UDim2.fromOffset(3,3)
                pixel.Position=UDim2.fromOffset(3*(x-1),3*(y-1))
                pixel.BackgroundColor3=tones[id]
                pixel.Parent=icon
            end
        end
    end
end
local msg,untilTime="",0
local function notice(text,seconds)
    msg,untilTime=text,os.clock()+seconds
end
local pad=User.PreferredInput==Enum.PreferredInput.Gamepad
local guide,looked
local function hud(a,list)
    local rank=1
    for _,other in list do if other.points>a.points then rank+=1 end end
    score.Text=string.format("#%d    •    %d pts",rank,a.points)
    power.Visible=not a.egg
    flight(a.energy)
    reserve(a.mana)
    local button=if pad then "X" else "F"
    for id,icon in icons do icon.Visible=id==a.power end
    title.Text=names[a.power].."   ·   "..button
    title.TextColor3=tones[a.power]
    local step=math.min(12,math.floor(a.charge*12))
    if step~=lastStep then
        if step==12 then ready.TimePosition=0;ready:Play()
        elseif step>lastStep and step%3==0 then
            rise.PlaybackSpeed=.78+step*.09
            rise.TimePosition=0;rise:Play()
        end
        for i,dot in dots do dot.BackgroundColor3=if i<=step then gold else Color3.fromHex("43546C") end
        lastStep=step
    end
    detail.Text=if a.mana<Sim.normalCost then "Busca alitas   +20"
        elseif a.power==2 and a.ground then "Despega antes de soltar"
        elseif step==12 then "¡Suelta!   ·   35"
        elseif step>0 then "Cargando   "..math.floor(a.charge*100).."%"
        elseif a.mana<Sim.fullCost then "Toque 15   ·   Alita +20"
        else "Toque 15   ·   Mantén 35"
    local tip=guide(a,pad,os.clock()<untilTime,looked)
    if a.egg then
        hint.Text=string.format("¡Modo huevo!  ·  %s  ·  %.1f s",pad and "Palanca + A" or "WASD + Espacio",math.max(0,5-a.age))
        hint.TextColor3=gold
        hint.Visible=true
    else
        hint.Visible=tip~=nil or os.clock()<untilTime
        hint.Text=tip or msg
        hint.TextColor3=green
    end
end
Scene.build()
local ring=Instance.new("Part")
ring.Shape=Enum.PartType.Cylinder
ring.Size=V(.035,2.9,2.9)
ring.Anchored=true
ring.CanCollide=false
ring.CanTouch=false
ring.CanQuery=false
ring.CastShadow=false
ring.Material=Enum.Material.Neon
ring.Parent=workspace

local lock=require(script.Parent.Targeting).new(ui,Sim.pads,Scene.bugs)
guide=require(script.Parent.Guide)(Sim,Scene.bugs,lock)
local latest,own
local models={}
local yaw,pitch,manual=0,.38,0
local anchoredYaw,center,focus
local tap,use,shiftRun,drag=false,false,false,false
local casting=false
local flick=false
local extraDistance=0
local lastPointer
local tilt=0
local function stopDrag()
    if drag then User.MouseBehavior=Enum.MouseBehavior.Default end
    drag=false
    lastPointer=nil
end
local stick,look=Vector2.zero,Vector2.zero
local down={}
local key=Enum.KeyCode
local function recenter()
    if not own then return end
    local turn=angle(own.yaw-yaw)
    center={at=os.clock(),from=yaw,pitch=pitch,turn=turn,length=.22+.18*math.abs(turn)/math.pi}
    manual=os.clock()+1.5
end
local function rotate(dx,dy)
    if dx~=0 or dy~=0 then looked=true end
    yaw+=dx
    pitch=math.clamp(pitch+dy,.1,1.15)
    center,anchoredYaw=nil,nil
    manual=os.clock()+1.5
end
local function clear()
    lock.clear()
    flick=false
    stopDrag()
    casting=false
    table.clear(down)
    tap,use,drag,shiftRun=false,false,false,false
    stick,look=Vector2.zero,Vector2.zero
end
local gui=game:GetService("GuiService")
local focused=true
User.WindowFocusReleased:Connect(function() focused=false;clear() end)
User.WindowFocused:Connect(function() focused=true end)
User.GamepadDisconnected:Connect(function()
    clear()
    pad=#User:GetConnectedGamepads()>0
end)
User.GamepadConnected:Connect(function()
    pad=true
    notice("Mando conectado  ·  A o RT para aletear",3)
end)
User.TextBoxFocused:Connect(clear)
gui.MenuOpened:Connect(clear)
local function selectTarget(side)
    if not own or own.egg then return end
    if lock.select(own,latest,side) then
        manual,center=0,nil
    elseif side==0 then notice("Mira hacia un rival o una catarina",1.1) end
end
local function press(k)
    if down[k] then return end
    down[k]=true
    if k==key.ButtonL1 then selectTarget(0) end
    if k==key.Space or k==key.ButtonA or k==key.ButtonR2 then tap=true end
    if k==key.F or k==key.ButtonX then
        casting=own~=nil and not own.egg
    end
    if k==key.LeftShift or k==key.RightShift then shiftRun=own and own.ground end
    if k==key.C or k==key.ButtonR3 then recenter() end
end

local function release(k)
    down[k]=nil
    if (k~=key.F and k~=key.ButtonX) or not casting or down[key.F] or down[key.ButtonX] then return end
    casting=false
    if not own or own.egg then return end
    if own.power==2 and own.ground then notice("Despega para usar Meteorito",1)
    elseif own.mana<Sim.normalCost then notice("Recoge una alita dorada",1)
    else use=true end
end

-- Claim only flight controls, ahead of Roblox's default character actions.
local function gamepad(_,state,input)
    local result=Enum.ContextActionResult
    if not focused or gui.MenuIsOpen or gui.SelectedObject or User:GetFocusedTextBox() then
        clear()
        return result.Pass
    end
    local k=input.KeyCode
    if state==Enum.UserInputState.Cancel then clear();return result.Pass end
    local released=state==Enum.UserInputState.End
    if k==key.Thumbstick1 or k==key.Thumbstick2 then
        local v=if released then Vector2.zero else Vector2.new(input.Position.X,-input.Position.Y)
        if v.Magnitude<.16 then v=Vector2.zero else v=v.Unit*math.min(1,(v.Magnitude-.16)/.84) end
        if k==key.Thumbstick1 then
            stick=v
        else
            if lock.point and not flick and math.abs(v.X)>.72 and math.abs(v.Y)<.5 then
                flick=true
                selectTarget(math.sign(v.X))
            end
            if math.abs(v.X)<.33 then flick=false end
            look=if flick and lock.point then Vector2.zero else v
        end
    elseif released then
        release(k)
    elseif k==key.ButtonR2 or k==key.ButtonL2 then
        -- Hysteresis keeps a partially pressed trigger from repeating taps.
        if input.Position.Z>=.25 then press(k)
        elseif input.Position.Z<=.12 then down[k]=nil end
    elseif state==Enum.UserInputState.Begin then
        press(k)
    end
    return result.Sink
end
game:GetService("ContextActionService"):BindActionAtPriority("EggboundControls",gamepad,false,
    Enum.ContextActionPriority.High.Value,key.ButtonA,key.ButtonX,key.ButtonB,key.ButtonR1,
    key.ButtonL1,key.ButtonR2,key.ButtonL2,key.ButtonR3,key.Thumbstick1,key.Thumbstick2)

game:GetService("ContextActionService"):BindActionAtPriority("EggboundLock",function(_,state)
    if not focused or gui.MenuIsOpen or gui.SelectedObject or User:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
    if state==Enum.UserInputState.Begin then
        local side=(down[key.D] and 1 or 0)-(down[key.A] and 1 or 0)
        selectTarget(if lock.point then side else 0)
    end
    return Enum.ContextActionResult.Sink
end,false,Enum.ContextActionPriority.High.Value,key.Tab)

User.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.UserInputType==Enum.UserInputType.MouseButton2 then
        drag=true
        lastPointer=User:GetMouseLocation()
        User.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
    elseif input.UserInputType==Enum.UserInputType.Keyboard then
        press(input.KeyCode)
    end
end)
User.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Keyboard then release(input.KeyCode) end
    if input.UserInputType==Enum.UserInputType.MouseButton2 then stopDrag() end
end)
User.InputChanged:Connect(function(input)
    if drag and input.UserInputType==Enum.UserInputType.MouseMovement then
        local point=User:GetMouseLocation()
        local delta=point-(lastPointer or point)
        lastPointer=point
        if input.Delta.Magnitude>0 then delta=input.Delta end
        rotate(-delta.X*.004,delta.Y*.004)
    end
end)
User.LastInputTypeChanged:Connect(function(t)
    if t==Enum.UserInputType.Keyboard then pad=false
    elseif t.Name:find("Gamepad") then pad=true end
end)
remote.OnClientEvent:Connect(function(list,tick,mask)
    for _,a in list do
        if a.id~=player.UserId then continue end
        if not own then
            yaw=a.yaw
        elseif a.egg~=own.egg or a.reward~=own.reward then tap,use,casting=false,false,false end
        if own and Sim.zone(a.x,a.z)==Sim.arena and own.z>120 then
            lock.clear()
            manual,center,anchoredYaw,yaw,pitch=0,nil,nil,0,.38
        end
        if own and a.casts~=own.casts then cast.TimePosition=0;cast:Play() end
        if own and a.loot~=own.loot then
            chime.PlaybackSpeed=if a.prize==2 then 2.35 else 1.55
            chime.TimePosition=0;chime:Play()
            if a.prize==2 then notice("¡Diamante!   Vuelo y poder al máximo",1.3)
            elseif a.bugs~=own.bugs then notice("¡Catarina!   +20 de poder",.95) end
        end
        if own and a.reward>own.reward then notice("¡Poder robado!  "..(names[a.power] or ""),1.6)
        elseif own and a.kills>own.kills then notice("¡Derribo!  Persigue el huevo",1.4)
        elseif own and a.escaped>own.escaped then notice("¡Escapaste!   +5",1.3)
        elseif own and own.egg and not a.egg then notice("¡Otra vez al vuelo!",1.2) end
        Scene.sync(tick,mask,a)
        lock.sync(a,list)
        own=a
        latest=list
        hud(a,list)
    end
end)
local function axis(a,b) return (down[a] and 1 or 0)-(down[b] and 1 or 0) end
local predict=require(script.Parent:WaitForChild("Prediction")).new(Sim)
local lastSend=0
local sentCharge=false
Run:BindToRenderStep("EggboundFlight",Enum.RenderPriority.Camera.Value+1,function(dt)
    if not own then return end
    local now=os.clock()
    dt=math.min(.25,dt)
    local dir=stick+Vector2.new(axis(key.D,key.A),axis(key.S,key.W))
    if dir.Magnitude>1 then dir=dir.Unit end
    if dir.Magnitude<.03 then anchoredYaw=nil else anchoredYaw=anchoredYaw or yaw end
    local turn=axis(key.E,key.Q)+look.X
    if turn~=0 or look.Y~=0 then rotate(-turn*dt*2.6,look.Y*dt*1.65) end
    local move=rot(0,anchoredYaw or yaw,0):VectorToWorldSpace(V(dir.X,0,dir.Y))
    move=lock.assist(own,move)
    local shift=down[key.LeftShift] or down[key.RightShift]
    local input={
        x=move.X,z=move.Z,tap=tap,use=use,
        charging=casting,hold=not own.egg and (down[key.Space] or down[key.ButtonA] or down[key.ButtonR2])==true,
        dive=(down[key.ButtonB] or down[key.ButtonL2] or (shift and not shiftRun))==true,
        run=(down[key.ButtonR1] or shift)==true,
    }
    local view,seq,stepped=predict(own,input,dt)
    if stepped and (now-lastSend>=1/30 or tap or use or sentCharge~=casting) then
        remote:FireServer(input.x,input.z,tap,input.hold,input.dive,input.run,use,seq,casting)
        sentCharge=casting
        lastSend=now
        tap,use=false,false
    end
    local pos,heading
    for i,a in latest do
        if not models[i] or models[i].id~=a.id then
            if models[i] then models[i].destroy() end
            models[i]=Scene.rider(i,own.i)
            models[i].id=a.id
        end
        local p,h=models[i].update(if a==own then view else a,dt,now,latest,view,i==lock.slot)
        if a==own then pos,heading=p,h end
    end
    local tracking=lock.point and not center and now>manual and not drag and look.Magnitude==0
    local range=0
    if tracking then
        local delta=lock.point-pos
        range=delta.Magnitude
        if delta.X^2+delta.Z^2>3^2 then
            local desired=math.atan2(-delta.X,-delta.Z)
            yaw+=math.clamp(angle(desired-yaw)*dt*4,-dt*2.6,dt*2.6)
        end
        local incline=math.atan2(-delta.Y,math.max(range,6))
        pitch+=(math.clamp(.38+incline*.44,.13,.69)-pitch)*(1-math.exp(-dt*4))
    elseif center then
        local u=math.min(1,(now-center.at)/center.length)
        local blend=u*u*(3-2*u)
        yaw=center.from+center.turn*blend
        pitch=center.pitch+(.38-center.pitch)*blend
        if u>=1 then center=nil;anchoredYaw=nil end
    elseif now>manual and dir.Y<-.45 and not own.egg then
        yaw+=math.clamp(angle(heading-yaw)*dt*2.2,-dt*.785,dt*.785)
        pitch+=(.38-pitch)*(1-math.exp(-dt*2.4))
    end
    local floor=Sim.floor(pos.X,pos.Y,pos.Z)
    local height=pos.Y-floor
    local target=pos+V(0,if own.egg then 1.4 else 2.25,0)
    if tracking then target=target:Lerp(lock.point,.22) end
    if not focus or (focus-target).Magnitude>14 then focus=target end
    focus=focus:Lerp(target,1-math.exp(-dt*31))
    local steep=if own.egg then .12 elseif view.dive then .37 else math.clamp(height*.012,0,.22)
    if now<manual then steep=0 end
    local camera=workspace.CurrentCamera
    camera.CameraType=Enum.CameraType.Scriptable
    camera.FieldOfView=64
    extraDistance+=(math.min(6,range*.26)-extraDistance)*(1-math.exp(-dt*5))
    local dist=if own.egg then 14 else 17+extraDistance
    tilt+=(steep-tilt)*(1-math.exp(-dt*9))
    local eye=focus+rot(0,yaw,0):VectorToWorldSpace(V(0,dist*math.sin(pitch+tilt),dist*math.cos(pitch+tilt)))
    Scene.sight(eye,focus)
    camera.CFrame=CF(eye,focus)
    camera.Focus=CF(focus)
    ring.Transparency=if own.egg or view.vy>=0 or height<.25 then 1 else .5
    ring.CFrame=CF(pos.X,floor+.18,pos.Z)*rot(0,0,math.pi/2)
    ring.Color=green
    lock.draw(pos,view.dive)
end)
