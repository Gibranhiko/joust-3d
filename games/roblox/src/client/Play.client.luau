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
Sim.configure(require(Storage.Eggbound:WaitForChild("Routes")))
Sim.layout(remote:GetAttribute("Layout"))
local _,unpackState=require(Storage.Eggbound:WaitForChild("FlightState")).new(Sim)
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
local caption=panel(power,10,47,50,16,"PODER",11)
caption.BackgroundTransparency=1
caption.TextXAlignment=Enum.TextXAlignment.Left
local segments={}
for i=1,5 do
    segments[i]=panel(power,59+27*(i-1),50,24,10,"",10)
    segments[i].BackgroundTransparency=0
end
local uses=panel(power,194,47,36,16,"",12)
uses.BackgroundTransparency=1
local empty,blue=Color3.fromHex("43546C"),Color3.fromHex("68CFFF")
local detail=panel(power,9,65,219,19,"",12)
detail.BackgroundTransparency=1
detail.TextColor3=gold
local effects=Instance.new("SoundGroup")
effects.Name="EggboundEffects"
effects.Volume=1
effects.Parent=game:GetService("SoundService")
local menu
local function sound(file,speed,volume)
    local voice=Instance.new("Sound")
    voice.SoundId="rbxasset://sounds/"..file
    voice.PlaybackSpeed=speed
    voice.Volume=volume
    voice.SoundGroup=effects
    voice.Parent=ui
    return voice
end
local splash=sound("action_swim.mp3",1.05,.52)
local chime=sound("volume_slider.ogg",1.55,.32)
local warpTone=sound("volume_slider.ogg",1.18,.27)
local bumpTone=sound("action_jump.mp3",.72,.18)
local mix=require(script.Parent.Mix)(sound,Sim)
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
local actions={[0]="Salta y empuja","Sube y frena al rival","Cae sobre el rival","Embiste y rebota"}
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
local choice=require(script.Parent.PowerChoice)(ui,icons,names,tones,actions)
local chain=panel(ui,0,0,178,29,"",14)
chain.AnchorPoint=Vector2.new(.5,.5)
chain.TextColor3=gold
chain.Visible=false
local chainAt=-10
local streaks={"¡Buen golpe!","¡Doble!","¡Triple!","¡Imparable!","¡Legendario!"}
local rewardIcon,wonAt
local eggTip=panel(ui,0,0,134,24,"",13)
eggTip.AnchorPoint=Vector2.new(.5,1)
eggTip.Visible=false
local function rewardFrame(now)
    if not rewardIcon then return end
    if rewardIcon.preview then
        rewardIcon.view.Position=UDim2.fromScale(.5,.38)
        rewardIcon.scale.Scale=2.7
        if now-wonAt>=.12 then rewardIcon.view:Destroy();rewardIcon=nil end
        return
    end
    local t=math.clamp((now-wonAt-.2)/.55,0,1)
    local u=t*t*(3-2*t)
    local target=icons[rewardIcon.id]
    local start=ui.AbsoluteSize*Vector2.new(.5,.38)
    local finish=target.AbsolutePosition-ui.AbsolutePosition+target.AbsoluteSize*.5
    local p=start:Lerp(finish,u)
    rewardIcon.view.Position=UDim2.fromOffset(p.X,p.Y-42*math.sin(t*math.pi))
    rewardIcon.scale.Scale=1+2.3*(1-u)
    rewardIcon.view.Rotation=20*math.sin(t*math.pi)
    if t>=1 then rewardIcon.view:Destroy();rewardIcon=nil end
end
local function transfer(id,now,preview)
    if rewardIcon then rewardIcon.view:Destroy() end
    local view=icons[id]:Clone()
    view.AnchorPoint=Vector2.new(.5,.5)
    view.Visible=true
    view.ZIndex=6
    for _,pixel in view:GetChildren() do if pixel:IsA('GuiObject') then pixel.ZIndex=7 end end
    view.Parent=ui
    rewardIcon={view=view,id=id,preview=preview,scale=Instance.new("UIScale",view)}
    wonAt=now
end
local function trackEgg(a,list,camera)
    eggTip.Visible=false
    if a.egg or a.defeat>0 then return end
    local closest,dist=nil,35^2
    for _,b in list do
        if not b.egg or b.age>=5 or not Sim.opponents(a,b) then continue end
        local d=(a.x-b.x)^2+(a.z-b.z)^2
        if d<dist then closest,dist=b,d end
    end
    if not closest then return end
    local p,seen=camera:WorldToScreenPoint(V(closest.x,closest.y+3.6,closest.z))
    if not seen or p.Y<96 then return end
    eggTip.Visible=true
    eggTip.Position=UDim2.fromOffset(p.X,p.Y-18)
    local ready=closest.age>=1.5
    eggTip.TextColor3=if ready then gold else blue
    eggTip.Text=names[closest.power]..(if ready then string.format("  ·  %.1f",5-closest.age) else "  ·  Síguelo")
    eggTip.TextColor3=tones[closest.power]
end
local priority,homePending=0,false
local msg,untilTime="",0
local function notice(text,seconds,weight)
    if os.clock()<untilTime and priority>(weight or 0) then return end
    priority=weight or 0
    msg,untilTime=text,os.clock()+seconds
end
local pad=User.PreferredInput==Enum.PreferredInput.Gamepad
local touch=User.PreferredInput==Enum.PreferredInput.Touch
local Identity=require(script.Parent.Identity)
local resetTouch,updateTouch
local guide,looked
local buildKey,sentBuild=nil,false
local function hud(a,list)
    local rank=1
    for _,other in list do if other.points>a.points then rank+=1 end end
    local goal=Sim.threshold[a.nest]
    score.Text=string.format("%s  Tú  #%d  ·  %d pts",Identity.marks[a.i],rank,a.points)
    updateTouch(a,touch,Sim.canBuild(a),a.mana<Sim.cost)
    if a.savePending then
        score.TextSize=13
        score.Text..="\nGuardado pendiente"
    elseif goal and Sim.garden(a.x,a.z) then
        score.TextSize=13
        score.Text..="\nNido  "..math.min(goal,a.history+a.points).."/"..goal
    else score.TextSize=15 end
    power.Visible=not a.egg and a.defeat==0
    score.Visible=a.defeat==0
    if a.defeat>0 then hint.Visible=false;return end
    flight(a.energy)
    local n=math.floor(a.mana/Sim.cost)
    uses.Text=n.."/5"
    for i,segment in segments do
        segment.BackgroundColor3=if i>n then empty elseif a.primed then gold else blue
    end
    local button=if touch then (if Sim.canBuild(a) then "Nido" else "Poder") elseif pad then "X" else "F"
    for id,icon in icons do icon.Visible=id==a.power end
    title.Text=names[a.power].."   ·   "..button
    title.TextColor3=if a.primed then gold else tones[a.power]
    detail.Text=if n==0 then "Busca las alas azules"
        elseif a.power==2 and a.ground then "Despega para usar Meteorito"
        elseif a.primed then "Siguiente uso potenciado"
        else actions[a.power]
    if homePending and not a.egg and os.clock()>=untilTime then
        homePending=false
        if Sim.unlocked(a) then notice("¡Puedes mejorar tu nido en el jardín!",2) end
    end
    local busy=os.clock()<untilTime
    local tip=guide(a,pad,busy,looked,touch)
    if Sim.atHome(a) then
        if Sim.canBuild(a) and (a.building>0 or not busy) then
            local progress=if a.building>0 then "  "..math.floor(a.building*100/60).."%" else ""
            tip="Mantén "..button.."  ·  Mejorar nido"..progress
            title.Text="Mejorar nido   ·   "..button
        end
    end
    if not menu.ready then hint.Visible=false;return end
    if a.wet>0 or a.heat>0 or a.gateTime>0 then
        local jump=if touch then (if a.egg then "Brincar" else "Aletear") elseif pad then "A" else "Espacio"
        hint.Text=if a.wet>0 then "¡Sal del agua!  ·  "..jump elseif a.heat>0 then "¡Lava!  ·  Busca tierra firme" else "Portal  ·  "..math.floor(a.gateTime*100/36).."%"
        hint.TextColor3=gold
        hint.Visible=true
    elseif a.stun>0 then
        hint.Text=if Sim.canShake(a) then "¡Reacciona!  ·  Pulsa "..(if touch then "Aletear" elseif pad then "A" else "Espacio").." varias veces" else "¡Mareo!"
        hint.TextColor3=gold
        hint.Visible=true
    elseif not a.egg and not a.ground and Sim.routes.wind(a.x,a.z) then
        hint.Text="Corriente ↓  ·  Aterriza para recargar"
        hint.TextColor3=gold
        hint.Visible=true
    elseif a.egg then
        hint.Text=string.format("¡Modo huevo!  ·  %s  ·  %.1f s",if touch then "Mueve y pulsa Brincar" elseif pad then "Palanca + A" else "WASD + Espacio",math.max(0,5-a.age))
        hint.TextColor3=gold
        hint.Visible=true
    else
        hint.Visible=tip~=nil or os.clock()<untilTime
        hint.Text=tip or msg
        hint.TextColor3=if busy and priority==3 then gold else green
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

local aim=require(script.Parent.Targeting).new(ui,Sim,Scene.bugs)
local makeGuide=require(script.Parent.Guide)
local latest,own
local models={}
local yaw,pitch,manual=0,.38,0
local anchoredYaw,center,focus
local tap,use,shiftRun,drag=false,false,false,false
local diveTap=false
local shown
local extraDistance=0
local nearGate=false
local cinema=Instance.new("ScreenGui")
cinema.Name="Impacto"
cinema.IgnoreGuiInset=true
cinema.ResetOnSpawn=false
cinema.DisplayOrder=2
cinema.Parent=ui.Parent
local flash=Instance.new("Frame")
flash.Size=UDim2.fromScale(1,1)
flash.BackgroundTransparency=1
flash.BorderSizePixel=0
flash.Parent=cinema
local arrived=-10
local defeat=require(script.Parent.Defeat)(cinema,Sim,panel,sound)
local synced,impact,impactScale=0,-10,0
local stomp=sound("action_jump_land.mp3",1.8,.27)
local lastPointer
local tilt,speedZoom,mixCave=0,0,0
local haptics=game:GetService("HapticService")
local buzzId=0
local function buzz(strength)
    if not pad or not menu.rumble or menu.open then return end
    local device=User:GetConnectedGamepads()[1]
    local motor=Enum.VibrationMotor.Small
    if not device or not haptics:IsMotorSupported(device,motor) then return end
    buzzId+=1
    local id=buzzId
    haptics:SetMotor(device,motor,strength)
    task.delay(.055+.04*strength,function()
        if id==buzzId and haptics:IsMotorSupported(device,motor) then haptics:SetMotor(device,motor,0) end
    end)
end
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
    if own and own.defeat>0 then return end
    if dx~=0 or dy~=0 then looked=true end
    yaw+=dx
    pitch=math.clamp(pitch+dy,.1,1.15)
    center,anchoredYaw=nil,nil
    manual=os.clock()+1.5
end
local function clear()
    choice.clear()
    chain.Visible=false
    if resetTouch then resetTouch() end
    aim.clear()
    buildKey=nil
    diveTap=false
    stopDrag()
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
end)
User.GamepadConnected:Connect(function()
    notice("Mando conectado",2)
end)
User.TextBoxFocused:Connect(clear)
gui.MenuOpened:Connect(clear)
local function press(k)
    if menu.open then return end
    if k==key.Tab then menu.settings();return end
    if own and own.defeat>0 then return end
    if down[k] then return end
    if k==key.Q and choice.accept() then return end
    if (k==key.R or k==key.ButtonL1) and choice.keep() then return end
    down[k]=true
    if k==key.Space or k==key.ButtonA or k==key.ButtonR2 then tap=true end
    local a=shown or own
    if (k==key.F or k==key.ButtonX) and a and not a.egg then
        if Sim.canBuild(a) then buildKey=k
        elseif Sim.protected(a) then notice("Espera a que termine la protección",.65)
        elseif a.power==2 and a.ground then notice("Despega para usar Meteorito",1)
        elseif a.mana<Sim.cost then notice("Recoge un par de alas azules",1)
        else use=true end
    end
    local shift=k==key.LeftShift or k==key.RightShift
    if shift then shiftRun=a and a.ground end
    if k==key.ButtonB or k==key.ButtonL2 or (shift and not shiftRun) then diveTap=true end
    if k==key.M then notice(mix.cycle(),1) end
    if k==key.C or k==key.ButtonR3 then recenter() end
end

local function release(k)
    down[k]=nil
    if buildKey==k then buildKey=nil end
end

-- Claim only flight controls, ahead of Roblox's default character actions.
local function gamepad(_,state,input)
    local result=Enum.ContextActionResult
    if not menu or menu.open then return result.Pass end
    if not focused or gui.MenuIsOpen or gui.SelectedObject or User:GetFocusedTextBox() then
        clear()
        return result.Pass
    end
    local k=input.KeyCode
    if state==Enum.UserInputState.Cancel then clear();return result.Pass end
    local released=state==Enum.UserInputState.End
    if k==key.Thumbstick1 or k==key.Thumbstick2 then
        local v=if released then Vector2.zero else Vector2.new(input.Position.X,-input.Position.Y)
        if v.Magnitude<.13 then v=Vector2.zero else v=v.Unit*math.min(1,(v.Magnitude-.13)/.87) end
        if k==key.Thumbstick1 then
            stick=v
        else
            look=v
        end
    elseif released then
        release(k)
    elseif k==key.ButtonR2 or k==key.ButtonL2 then
        -- Hysteresis keeps a partially pressed trigger from repeating taps.
        if input.Position.Z>=.2 then press(k)
        elseif input.Position.Z<=.09 then down[k]=nil end
    elseif state==Enum.UserInputState.Begin then
        press(k)
    end
    return result.Sink
end
game:GetService("ContextActionService"):BindActionAtPriority("EggboundControls",gamepad,false,
    Enum.ContextActionPriority.High.Value,key.ButtonA,key.ButtonX,key.ButtonB,key.ButtonR1,
    key.ButtonR2,key.ButtonL2,key.ButtonL1,key.ButtonR3,key.Thumbstick1,key.Thumbstick2)


User.InputBegan:Connect(function(input,processed)
    if processed or not menu or menu.open or input.KeyCode==key.Tab then return end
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
resetTouch,updateTouch=require(script.Parent:WaitForChild("Touch"))(ui,power,score,hint,press,release,
    function(v) stick=v end,rotate,
    function() return menu and not menu.open and focused and not gui.MenuIsOpen and not User:GetFocusedTextBox() end)
local profileRemote=Storage:WaitForChild("Profile")
menu=require(script.Parent:WaitForChild("Menu"))(ui,player,mix,effects,clear,Sim,profileRemote)
guide=makeGuide(Sim,Scene.bugs,aim,menu)
menu.accept=choice.accept
User:GetPropertyChangedSignal("PreferredInput"):Connect(function()
    clear()
    pad=User.PreferredInput==Enum.PreferredInput.Gamepad
    touch=User.PreferredInput==Enum.PreferredInput.Touch
end)
local private,nextEdit={},0
remote.OnClientEvent:Connect(function(list,tick,mask,stops,change)
    unpackState(list)
    for _,a in list do
        if a.id~=player.UserId then continue end
        if change then private=change end
        for k,v in private do a[k]=v end
        if menu.title then menu.homes(a,list) end
        if change then menu.profile(a) end
        if menu.ready and os.clock()>=nextEdit then
            local prefs=menu.preferences()
            if a.prefs~=prefs or a.learned~=menu.learned then
                profileRemote:FireServer(prefs,menu.learned)
                nextEdit=os.clock()+.25
            end
        end
        if not own then
            yaw=a.yaw
        elseif a.egg~=own.egg then tap,use,diveTap=false,false,false;aim.clear() end
        if own and (a.skim>own.skim or a.impactId>own.impactId or a.kills>own.kills or a.bugs>own.bugs or a.grace>own.grace) then
            aim.rebound()
            diveTap=false
        end
        synced=os.clock()
        choice.change(a,own,synced)
        if a.defeat>0 and (not own or own.defeat==0) then
            clear()
            eggTip.Visible=false
            if rewardIcon then rewardIcon.view:Destroy();rewardIcon=nil end
            untilTime,center,extraDistance=0,nil,0
            defeat.start(a,list,yaw,pitch)
        elseif own and own.defeat>0 and a.defeat==0 then
            clear()
            defeat.finish()
            yaw,pitch,manual,tilt,focus=a.yaw,.38,0,0,nil
            notice("¡Al vuelo!  ·  2 s de protección",1.4)
        end
        if own and a.warps~=own.warps then
            aim.clear()
            manual,center,anchoredYaw,yaw,pitch,focus=0,nil,nil,0,.38,nil
            local arena=Sim.zone(a.x,a.z)==Sim.arena
            flash.BackgroundColor3=if arena then Color3.fromHex("FF9970") else green
            arrived=os.clock()
            warpTone.PlaybackSpeed=if arena then 1.65 else 1.35
            warpTone:Play()
            notice(if arena then "Arena  ·  2 s de protección" else "Jardín  ·  Zona segura",1.9)
        end
        local gate=Sim.gate(a.z,a.x)
        local close=a.defeat==0 and not a.egg and a.y>=(gate.y or 0)-1 and a.y<gate.h+3 and (a.x-gate.x)^2+(a.z-gate.z)^2<9^2
        if close and not nearGate and a.lockout==0 then
            notice("Quédate en el portal para viajar",1.6)
            warpTone.PlaybackSpeed=.94
            warpTone:Play()
        end
        nearGate=close
        if own and a.strike>own.strike then
            impact,impactScale=synced,if a.strong then 5.2 else 3.6
            buzz(if a.strong then .78 else .57)
        elseif own and (a.bugs>own.bugs or a.skim>own.skim or a.impactId>own.impactId) then
            impact,impactScale=synced,if a.bugs>own.bugs then 2.3 else 3
            buzz(.4)
        elseif own and a.grace>own.grace then
            impact,impactScale=synced,1.6
            buzz(.32)
        end
        if own and a.bump>own.bump then
            bumpTone:Play()
            if not a.egg and not Sim.garden(a.x,a.z) then notice("−10 de vuelo",.7) end
        end
        if own and not menu.title then
            mix.events(a,own)
            if a.wet>0 and own.wet==0 then splash:Play() end
            if a.heat>0 and own.heat==0 then stomp:Play() end
        end
        if own and a.loot~=own.loot then
            chime.PlaybackSpeed=if a.prize==2 then 2.35 elseif a.bugs~=own.bugs then 1.14 else 1.55
            chime.TimePosition=0;chime:Play()
            local gained=a.mana>own.mana
            if a.prize==3 then notice("Cristal ancestral  ·  +50 pts y adorno de nido",2,3)
            elseif a.prize==2 then notice("¡Poder dorado!   Todo al máximo",1.3)
            elseif a.bugs~=own.bugs and a.combo<2 then notice(if gained then "+3 pts   ·   +1 uso" else "+3 pts",.95)
            elseif gained then notice("Alas azules   ·   +1 uso",.7) end
        end
        if own and (a.hit>own.hit or a.kills>own.kills or (a.reward>own.reward and a.offer>0)) then
            buzz(if a.reward>own.reward then .85 else .55)
            impact=synced
            impactScale=if a.hit>own.hit then 5 elseif a.kills>own.kills then 3.4 else 5.5
            if a.reward==own.reward then stomp:Play() end
        end
        if own and a.reward>own.reward then
            if a.offer>0 then transfer(a.offer,synced,true)
            elseif own.power==a.power then notice("¡Recarga completa!   +5 pts",1.4,3)
            end
        elseif own and a.kills>own.kills then notice("¡Derribo!  Persigue el huevo",1.4,2)
        elseif own and a.escaped>own.escaped then notice("¡Escapaste!   +5",1.3) end
        if own and own.offer>0 and a.power==own.offer and not a.egg and a.power~=own.power then
            transfer(a.power,synced)
            chime.PlaybackSpeed=1.35
            chime:Play()
            task.delay(.12,function() chime.PlaybackSpeed=2;chime:Play() end)
        end
        if own and a.combo>1 and (a.kills>own.kills or a.bugs>own.bugs) then
            chainAt=synced
            chain.Text=streaks[math.min(a.combo,5)].." ×"..a.combo.."   +"..a.bonus
            chime.PlaybackSpeed=math.min(2.8,1.5+a.combo*.23)
            chime:Play()
        end
        if own and a.nest>own.nest and own.building>0 then
            notice(if a.nest==3 then "¡Tu casita está lista!" else "¡Nido mejorado!",1.8)
            for i=1,3 do
                task.delay((i-1)*.13,function()
                    chime.PlaybackSpeed=1.38*1.26^(i-1)
                    chime:Play()
                end)
            end
        elseif own and a.history+a.points>=100 and Sim.unlocked(a) and not Sim.unlocked(own) then
            homePending=true
        end
        Scene.sync(tick,mask,a,stops)
        Scene.nests(list,a,menu.title,menu.preview)
        if menu.preview then
            local site=Sim.sites[menu.preview.site]
            local preview=table.clone(a)
            preview.x,preview.z=site.x,site.z
            menu.preview.view=preview
        end
        own=a
        latest=list
        if not menu.open then hud(a,list) end
    end
end)
profileRemote:FireServer()
local function axis(a,b) return (down[a] and 1 or 0)-(down[b] and 1 or 0) end
local predict=require(script.Parent:WaitForChild("Prediction")).new(Sim)
local lastSend=0
local sentDive=false
Run:BindToRenderStep("EggboundFlight",Enum.RenderPriority.Camera.Value+1,function(dt)
    if not own then return end
    local now=os.clock()
    dt=math.min(.25,dt)
    local out=own.defeat>0 or not menu.ready
    local offset=math.clamp(now-synced,0,.05)
    local dir=stick+Vector2.new(axis(key.D,key.A),axis(key.S,key.W))
    if dir.Magnitude>1 then dir=dir.Unit end
    if dir.Magnitude<.03 then anchoredYaw=nil else anchoredYaw=anchoredYaw or yaw end
    local turn=axis(key.E,key.Q)+look.X
    if turn~=0 or look.Y~=0 then rotate(-turn*dt*2.6,look.Y*dt*1.65) end
    local move=rot(0,anchoredYaw or yaw,0):VectorToWorldSpace(V(dir.X,0,dir.Y))
    local shift=down[key.LeftShift] or down[key.RightShift]
    local diving=false
    local downDive=diveTap or down[key.ButtonB] or down[key.ButtonL2] or (shift and not shiftRun)
    if not menu.open and not out and focused and not gui.MenuIsOpen and not User:GetFocusedTextBox() then
        move,diving=aim.step(shown or own,latest,move,downDive==true,tap,now)
    end
    diveTap=false
    if buildKey and not Sim.canBuild(shown or own) then buildKey=nil end
    local building=buildKey~=nil
    local input={
        x=move.X,z=move.Z,tap=tap,use=use,
        hold=not own.egg and (down[key.Space] or down[key.ButtonA] or down[key.ButtonR2])==true,
        dive=diving,
        run=(touch and own.ground and stick.Magnitude>=.88) or (down[key.ButtonR1] or shift)==true,
    }
    if out or menu.open then input={x=0,z=0} end
    local view,seq,stepped=menu.preview and menu.preview.view or own,0,false
    if not menu.title and menu.ready then view,seq,stepped=predict(own,input,dt) end
    local audible=focused and not gui.MenuIsOpen
    mix.update(view,dt,audible and not out and not menu.title,latest,menu.title,audible)
    shown=view
    choice.draw(own,now,touch,pad,menu.open)
    chain.Visible=not menu.open and not out and not own.egg and now-chainAt<.8
    if chain.Visible then chain.Position=UDim2.new(.5,0,.4,-22*(now-chainAt)) end
    if stepped and (now-lastSend>=1/30 or tap or use or sentDive~=diving or sentBuild~=building) then
        remote:FireServer(input.x,input.z,tap,input.hold,input.dive,input.run,use,seq,building,choice.take())
        sentBuild=building
        sentDive=diving
        lastSend=now
        tap,use=false,false
    end
    local intro=if menu.title then 1 elseif menu.launch then 1-math.min(1,(now-menu.launch)/.85) else 0
    intro=intro*intro*(3-2*intro)
    local pos,heading
    for i,a in latest do
        if not models[i] or models[i].id~=a.id then
            if models[i] then models[i].destroy() end
            models[i]=Scene.rider(i,own.i,a.id)
            models[i].id=a.id
        end
        local p,h=models[i].update(if a==own then view else a,dt,now,latest,view,i==aim.slot,offset,intro)
        if a==own then pos,heading=p,h end
    end
    if own.defeat>0 then
        local camera=workspace.CurrentCamera
        camera.CameraType=Enum.CameraType.Scriptable
        local elapsed=((if own.cause~="" then Sim.fallSteps else Sim.defeatSteps)-own.defeat)*Sim.dt+offset
        local eye,subject=defeat.render(camera,flash,elapsed)
        Scene.sight(eye,subject,elapsed<2.15,dt)
        ring.Transparency=1
        return
    end
    local tracking=menu.auto and diving and aim.point and not center and now>manual and not drag and look.Magnitude==0
    if center then
        local u=math.min(1,(now-center.at)/center.length)
        local blend=u*u*(3-2*u)
        yaw=center.from+center.turn*blend
        pitch=center.pitch+(.38-center.pitch)*blend
        if u>=1 then center=nil;anchoredYaw=nil end
    elseif menu.auto and now>manual and dir.Y<-.45 and not own.egg then
        yaw+=math.clamp(angle(heading-yaw)*dt*2.2,-dt*.785,dt*.785)
        pitch+=(.38-pitch)*(1-math.exp(-dt*2.4))
    end
    local floor=Sim.floor(pos.X,pos.Y,pos.Z)
    local height=pos.Y-floor
    local target=pos+V(0,if own.egg then 1.4 else 2.25,0)
    if tracking then target=target:Lerp(aim.point,.13) end
    if not focus or (focus-target).Magnitude>14 then focus=target end
    focus=focus:Lerp(target,1-math.exp(-dt*31))
    local steep=if own.egg then .12 elseif view.dive then .37 else math.clamp(height*.012,0,.22)
    if now<manual or not menu.auto then steep=0 end
    local camera=workspace.CurrentCamera
    camera.CameraType=Enum.CameraType.Scriptable
    local warp=math.max(0,1-(now-arrived)/.35)
    local elapsed=if choice.paused(now) then .045 else now-impact
    -- Hold just the camera accent, never the simulation or the controls.
    local kick=impactScale*math.sin(math.pi*.5*math.clamp(math.min(elapsed/.045,(.22-elapsed)/.135),0,1))
    local speed=math.sqrt(view.vx^2+view.vz^2+math.min(0,view.vy)^2)
    speedZoom+=((if own.egg then 0 elseif view.dive then 6 else math.clamp((speed-13)*.16,0,5))-speedZoom)*(1-math.exp(-dt*9))
    camera.FieldOfView=64+speedZoom+warp*9-kick
    flash.BackgroundTransparency=1-.46*warp*warp
    extraDistance+=((if tracking then 1.4 else 0)-extraDistance)*(1-math.exp(-dt*5))
    local inside=Sim.routes.cave(pos.X,pos.Y,pos.Z)
    mixCave+=((if inside then 1 else 0)-mixCave)*(1-math.exp(-dt*12))
    local dist=if own.egg then 14 else 17+extraDistance
    dist+=(9-dist)*mixCave
    tilt+=(steep-tilt)*(1-math.exp(-dt*13))
    local eye=focus+rot(0,yaw,0):VectorToWorldSpace(V(0,dist*math.sin(pitch+tilt),dist*math.cos(pitch+tilt)))
    if menu.title or menu.launch then
        local drift=math.sin(now*.21)*1.65
        eye=eye:Lerp(pos+V(drift,5.7+.4*math.sin(now*.36),10.8),intro)
        if intro==0 then menu.launch=nil end
    end
    if inside then eye=V(eye.X,math.clamp(eye.Y,1,if pos.X>400 then 15.4 else 11.4),eye.Z) end
    if view.wet>0 then eye=V(eye.X,math.max(eye.Y,if Sim.routes.land(pos.X,pos.Z,0) then 2 else Sim.routes.sea+2),eye.Z) end
    local terrain=Sim.routes.height(eye.X,eye.Z)
    if terrain>0 and eye.Y<terrain+1 then eye=V(eye.X,terrain+1,eye.Z) end
    Scene.sight(eye,pos,own.egg,dt)
    local subject=if intro>0 then focus:Lerp(pos+V(-3.75,2.4,0),intro) else focus
    camera.CFrame=CF(eye,subject)
    camera.Focus=CF(subject)
    if menu.open then ring.Transparency=1;return end
    ring.Transparency=if own.egg or view.vy>=0 or height<.25 then 1 else .5
    ring.CFrame=CF(pos.X,floor+.23,pos.Z)*rot(0,0,math.pi/2)
    ring.Color=if floor<=0 and Sim.routes.risk(pos.X,pos.Z,0)~="" then Color3.fromHex("FF6547") else green
    rewardFrame(now)
    trackEgg(own,latest,camera)
    aim.draw(pos)
end)
