-- Only the captured player's camera and interface pause. The server owns the clock.
local Players=game:GetService("Players")
local Identity=require(script.Parent.Identity)
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local function smooth(u)
    u=math.clamp(u,0,1)
    return u*u*(3-2*u)
end
return function(ui,sim,panel,sound)
    local edges={}
    for i=0,1 do
        local edge=Instance.new("Frame")
        edge.Size=UDim2.fromScale(1,.36)
        edge.Position=UDim2.fromScale(0,.64*i)
        edge.BackgroundColor3=Color3.fromHex("190E2B")
        edge.BorderSizePixel=0
        edge.Visible=false
        edge.Parent=ui
        local gradient=Instance.new("UIGradient")
        gradient.Rotation=if i==0 then 90 else -90
        gradient.Transparency=NumberSequence.new(0,1)
        gradient.Parent=edge
        table.insert(edges,edge)
    end
    local banner=panel(ui,0,0,360,72,"",16)
    banner.AnchorPoint=Vector2.new(.5,.5)
    banner.Position=UDim2.fromScale(.5,.74)
    banner.Visible=false
    local title=panel(banner,0,6,360,33,"¡Se comieron tu huevo!",23)
    title.TextColor3=Color3.fromHex("FFD189")
    local detail=panel(banner,0,37,360,25,"",14)
    title.BackgroundTransparency,detail.BackgroundTransparency=1,1
    local bite=sound("action_jump_land.mp3",1.42,.65)
    local fall=sound("action_jump.mp3",.82,.38)
    local chime=sound("volume_slider.ogg",1.75,.35)
    local splash=sound("action_swim.mp3",1.24,.6)
    local hazard=false
    local origin,destination,fromYaw,turn,pitch0
    local played,returned=false,false
    local function start(a,list,yaw,pitch)
        origin=V(a.x,a.y+1.4,a.z)
        local x,z,heading,y=sim.returnPoint(a)
        destination=V(x,(y or 0)+2.25,z)
        fromYaw,pitch0=yaw,pitch
        turn=math.atan2(math.sin(heading-yaw),math.cos(heading-yaw))
        local rival=list[a.captor]
        local owner=if a.captorId~=0 then Players:GetPlayerByUserId(a.captorId) else nil
        local name=if owner then owner.DisplayName elseif rival and a.captorId==0 then
            Identity.names[a.captor] else "Un rival"
        detail.TextScaled=true
        hazard=a.cause~=""
        played,returned=false,false
        if hazard then
            title.Text=if a.cause=="lava" then "¡La lava quema!" elseif a.cause=="void" then "¡Fuera de la isla!" else "¡Al agua!"
            detail.Text="Regresando a salvo  ·  Conservas tus puntos"
            if a.cause=="water" then splash:Play() else bite:Play() end
        else
            title.Text="¡Se comieron tu huevo!"
            detail.Text=name.." te capturó  ·  Reapareciendo…"
            bite:Play()
        end
    end
    local function finish()
        banner.Visible=false
        for _,edge in edges do edge.Visible=false end
    end
    local function render(camera,flash,elapsed)
        if hazard then elapsed*=2.15/(sim.dt*(sim.fallSteps-sim.revealSteps)) end
        local travel=smooth((elapsed-1.65)/.5)
        local shade=smooth(elapsed/.18)*(1-smooth((elapsed-1.64)/.43))
        for _,edge in edges do
            edge.Visible=shade>0
            edge.BackgroundTransparency=1-.87*shade
        end
        banner.Visible=elapsed>=.42 and elapsed<1.86
        banner.Position=UDim2.fromScale(.5,.72+.05*(1-smooth((elapsed-.42)/.22)))
        if not played and elapsed>=.22 then played=true;fall:Play() end
        if played then fall.PlaybackSpeed=.84-.42*smooth((elapsed-.22)/.62) end
        if not returned and elapsed>=2.15 then returned=true;chime:Play() end
        local zoom=smooth((elapsed-.15)/.48)*(1-travel)
        local center=if hazard then (if travel<.5 then origin else destination) else origin:Lerp(destination,travel)
        local angle=pitch0+(.38-pitch0)*travel+.12*(1-travel)
        local distance=14+3*travel-2*zoom
        local eye=center+R(0,fromYaw+turn*travel,0):VectorToWorldSpace(V(0,distance*math.sin(angle),distance*math.cos(angle)))
        local shake=.022*math.sin(elapsed*61)*math.max(0,1-elapsed/.17)
        camera.CFrame=C(eye,center)*R(0,0,shake)
        camera.Focus=C(center)
        camera.FieldOfView=64-10*zoom
        flash.BackgroundColor3=Color3.fromHex("160F29")
        flash.BackgroundTransparency=1-math.sin(travel*math.pi)^2
        return eye,center-V(0,1.4+.85*travel,0)
    end
    return {start=start,finish=finish,render=render}
end
