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
local power=panel(ui,16,12,214,63,"",15)
local energy=panel(ui,26,65,194,5,"",10)
energy.BackgroundColor3=green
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
local hint=panel(ui,0,84,350,38,"",15)
hint.AnchorPoint=Vector2.new(.5,0)
hint.Position=UDim2.new(.5,0,0,84)
local names={"Tornado","Meteorito","Dash"}
local msg,untilTime="",0
local function notice(text,seconds)
    msg,untilTime=text,os.clock()+seconds
end
local pad=User.GamepadEnabled
local function hud(a,list)
    local rank=1
    for _,other in list do if other.points>a.points then rank+=1 end end
    score.Text=string.format("#%d    •    %d pts",rank,a.points)
    energy.Size=UDim2.fromOffset(194*a.energy/100,5)
    energy.BackgroundColor3=if a.energy<25 then gold else green
    local state=if a.boost>0 or a.meteor then "En uso" elseif a.cooldown>0 then string.format("%.1f s",a.cooldown) elseif a.power==2 and a.ground then "En el aire" else (pad and "X" or "F")
    local title=if a.power==0 then "Atrapa un huevo" else names[a.power].."  ·  "..state
    power.Text=title.."\nEnergía  "..math.floor(a.energy).."%"
    power.Visible=not a.egg
    energy.Visible=not a.egg
    if a.egg then
        hint.Text=string.format("¡Modo huevo!  ·  %s  ·  %.1f s",pad and "Palanca + A" or "WASD + Espacio",math.max(0,5-a.age))
        hint.TextColor3=gold
        hint.Visible=true
    else
        hint.Visible=os.clock()<untilTime
        hint.Text=msg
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

local latest,own
local models={}
local yaw,pitch,manual=0,.38,0
local anchoredYaw,center,focus
local tap,use,shiftRun,drag=false,false,false,false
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
    yaw+=dx
    pitch=math.clamp(pitch+dy,.1,1.15)
    center,anchoredYaw=nil,nil
    manual=os.clock()+1.5
end
local function clear()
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
    pad=#User:GetConnectedGamepads()>0
end)
User.GamepadConnected:Connect(function()
    pad=true
    notice("Mando conectado  ·  A o RT para aletear",3)
end)
User.TextBoxFocused:Connect(clear)
gui.MenuOpened:Connect(clear)
local function press(k)
    if down[k] then return end
    down[k]=true
    if k==key.Space or k==key.ButtonA or k==key.ButtonR2 then tap=true end
    if k==key.F or k==key.ButtonX then
        use=true
        if own and not own.egg then
            if own.cooldown>0 then notice("Recargando…",.65)
            elseif own.power==2 and own.ground then notice("Despega para usar Meteorito",1)
            elseif own.power==0 then notice("Derriba a un rival y captura su huevo",1.7) end
        end
    end
    if k==key.LeftShift or k==key.RightShift then shiftRun=own and own.ground end
    if k==key.C or k==key.ButtonR3 then recenter() end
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
        if k==key.Thumbstick1 then stick=v else look=v end
    elseif released then
        down[k]=nil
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
    key.ButtonR2,key.ButtonL2,key.ButtonR3,key.Thumbstick1,key.Thumbstick2)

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
    if input.UserInputType==Enum.UserInputType.Keyboard then down[input.KeyCode]=nil end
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
remote.OnClientEvent:Connect(function(list)
    for _,a in list do
        if a.id~=player.UserId then continue end
        if not own then
            yaw=a.yaw
            notice(if pad then "A/RT · Aletea    B/LT · Picada    RB · Corre    X · Poder" else "Espacio · Aletea     Shift · Corre o cae en picada",6)
        elseif a.egg~=own.egg then tap,use=false,false end
        if own and a.reward>own.reward then notice("¡Poder robado!  "..(names[a.power] or ""),1.6)
        elseif own and a.kills>own.kills then notice("¡Derribo!  Persigue el huevo",1.4)
        elseif own and a.escaped>own.escaped then notice("¡Escapaste!   +5",1.3)
        elseif own and own.egg and not a.egg then notice("¡Otra vez al vuelo!",1.2) end
        own=a
        latest=list
        hud(a,list)
    end
end)
local function axis(a,b) return (down[a] and 1 or 0)-(down[b] and 1 or 0) end
local predict=require(script.Parent:WaitForChild("Prediction")).new(Sim)
local lastSend=0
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
    local shift=down[key.LeftShift] or down[key.RightShift]
    local input={
        x=move.X,z=move.Z,tap=tap,use=use,
        hold=not own.egg and (down[key.Space] or down[key.ButtonA] or down[key.ButtonR2])==true,
        dive=(down[key.ButtonB] or down[key.ButtonL2] or (shift and not shiftRun))==true,
        run=(down[key.ButtonR1] or shift)==true,
    }
    local view,seq,stepped=predict(own,input,dt)
    if stepped and (now-lastSend>=1/30 or tap or use) then
        remote:FireServer(input.x,input.z,tap,input.hold,input.dive,input.run,use,seq)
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
        local p,h=models[i].update(if a==own then view else a,dt,now)
        if a==own then pos,heading=p,h end
    end
    if center then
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
    if not focus or (focus-target).Magnitude>14 then focus=target end
    focus=focus:Lerp(target,1-math.exp(-dt*31))
    local steep=if own.egg then .12 elseif view.dive then .37 else math.clamp(height*.012,0,.22)
    if now<manual then steep=0 end
    local camera=workspace.CurrentCamera
    camera.CameraType=Enum.CameraType.Scriptable
    camera.FieldOfView=64
    local dist=if own.egg then 14 else 17
    tilt+=(steep-tilt)*(1-math.exp(-dt*9))
    local eye=focus+rot(0,yaw,0):VectorToWorldSpace(V(0,dist*math.sin(pitch+tilt),dist*math.cos(pitch+tilt)))
    Scene.sight(eye,focus)
    camera.CFrame=CF(eye,focus)
    camera.Focus=CF(focus)
    ring.Transparency=if own.egg or view.vy>=0 or height<.25 then 1 else .5
    ring.CFrame=CF(pos.X,floor+.18,pos.Z)*rot(0,0,math.pi/2)
    ring.Color=green
end)
