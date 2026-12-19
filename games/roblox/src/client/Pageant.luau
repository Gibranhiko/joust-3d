local R=require(game:GetService("ReplicatedStorage").Eggbound.Coronation)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local function ramp(t) return math.clamp(t,0,1) end

return function(root,part,disc,model,ui,sound)
    local function oval(m,x,y,z,w,h,d,color,tilt)
        local p=part(m,"Ball",Vector3.one,C(x,y,z)*A(0,0,tilt or 0),color)
        local mesh=Instance.new("SpecialMesh")
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Scale=V(w,h,d)
        mesh.Parent=p
        return p
    end
    local function crown(m,y,r,n)
        disc(m,0,y,0,r,.48*r,"FFB630")
        for i=1,n do
            local theta=i*2*pi/n
            local x,z=.84*r*sin(theta),.84*r*cos(theta)
            part(m,"Block",V(.52*r,.52*r,.22*r),C(x,y+.28*r,z)*A(0,theta,pi/4),"FFDE54")
        end
        oval(m,0,y,r,r*.36,r*.42,r*.22,"D72960")
    end
    local function potato(baby)
        local m=model(nil,"Royal")
        if not baby then
            oval(m,0,3.1,-1,8,6,4,"802087")
            oval(m,0,5,-.8,8,2,4,"FFF4D5")
        end
        oval(m,0,4.3,0,6.5,7.6,5.6,if baby then "FFD184" else "DA8A42",.15)
        for _,s in {-1,1} do
            oval(m,s*1.6,.57,.8,2,1.15,2.6,"572844")
            oval(m,s*3.25,3,.7,1.25,1.4,1.3,"FFF4D5")
            oval(m,s*1.85,4,2.22,1,.5,.25,"F17153")
            oval(m,s*1.12,4.93,2.64,.52,if baby then 1.1 else .74,.38,"392039")
            oval(m,s*1.12-.06,5.11,2.81,.16,.17,.09,"FFFFFF")
            oval(m,s*2.14,6,1.59,.44,.64,.27,"BB6837",s*.5)
            if baby then
                oval(m,s*.75,7.98,0,2,1.2,1.3,"FF456A",s*.4)
            else
                oval(m,s*1.2,5.59,2.58,1.26,.26,.3,"482035",s*.2)
                oval(m,s*.83,3.92,2.8,2,.82,.76,"482035",-s*.27)
                oval(m,s*1.78,3.85,2.55,1.09,.48,.58,"482035",s*.54)
            end
        end
        oval(m,0,if baby then 3.95 else 3.24,2.69,.64,.45,.26,"562135")
        if baby then
            oval(m,0,7.98,.53,.98,.98,.98,"FFBE24")
        else
            crown(m,7.54,2.26,9)
        end
        m.WorldPivot=CFrame.identity
        if baby then m:ScaleTo(.43) end
        return m
    end

    local garden=model(nil,"Brotes")
    local rocks={}
    local function spray(p,smoke)
        local e=Instance.new("ParticleEmitter")
        e.Enabled=false
        e.Texture="rbxasset://textures/particles/"..(if smoke then "smoke_main.dds" else "sparkles_main.dds")
        e.Color=ColorSequence.new(Color3.fromHex(if smoke then "E7B380" else "FFE047"))
        e.Lifetime=NumberRange.new(.45,1)
        e.Speed=NumberRange.new(4,10)
        e.SpreadAngle=Vector2.new(75,75)
        e.Size=NumberSequence.new(if smoke then 4 else 1.1,0)
        e.Parent=p
        return e
    end
    for i,pos in R.stones do
        local m=model(garden,"Brote")
        local rock=oval(m,0,0,0,5.3,1.45,5.3,"97756A")
        disc(m,0,.1,0,2.7,.18,"614256")
        for j=1,i do
            local x=(j-(i+1)/2)*1.1
            oval(m,x,1,0,.78,1.65,.62,"8DEC54",-x*.46)
            oval(m,x,.62,1.4,.51,.42,.52,"FFE997")
        end
        m.WorldPivot=CFrame.identity
        local cf=C(pos.x,0,pos.z)
        m:PivotTo(cf)
        rocks[i]={m=m,p=rock,cf=cf,e=spray(rock,false)}
    end
    local stage=model(nil,"Fiesta")
    local dirt=disc(stage,R.x,.04,R.z,5,.1,"623740")
    local dust=spray(oval(stage,R.x,0,R.z,1,.1,1,"623740"),true)
    local glitter=spray(dirt,false)
    glitter.EmissionDirection=Enum.NormalId.Right
    local queen,kid,rain,hats=nil,nil,{},{}
    local function prepare(full)
        if not queen then
            queen=potato(false)
            queen.Parent=stage
        end
        if kid or not full then return end
        kid=potato(true)
        for i=1,16 do
            rain[i]=oval(stage,0,0,0,.62,.92,.6,if i%2==0 then "FFA434" else "FFDA70")
        end
    end

    local banner=Instance.new("TextLabel")
    banner.Size=UDim2.new(.42,0,.14,0)
    banner.AnchorPoint=Vector2.new(.5,0)
    banner.Position=UDim2.fromScale(.5,.71)
    banner.BackgroundTransparency=1
    banner.TextColor3=Color3.fromHex("FFE368")
    banner.TextStrokeColor3=Color3.fromHex("41183D")
    banner.TextStrokeTransparency=.05
    banner.Font=Enum.Font.FredokaOne
    banner.TextScaled=true
    banner.Visible=false
    banner.ZIndex=10
    banner.Parent=ui
    local cap=Instance.new("UISizeConstraint")
    cap.MaxSize=Vector2.new(640,112)
    cap.Parent=banner
    local note=sound("volume_slider.ogg",1,.36)
    local boom=sound("action_jump_land.mp3",.46,.6)
    local squeak=sound("action_jump.mp3",1.9,.36)
    local melody={1,1,1.26,1.5,0,1.26,1.5,2,1.89,1.5,1.26,1.5,0,1.12,1.26,1.5}
    local voice=if game:GetService("RunService"):IsStudio() then sound("Eggbound-Amanda.wav",1.075,.93) else nil
    local previous,beat,visible,won=0,-99,false,false
    local function hide()
        stage.Parent=nil
        banner.Visible=false
        visible=false
        beat=-99
        if voice then voice:Stop() end
    end
    return function(a,list,tick,signal,enabled,volume,earned)
        if not R.near(a,if garden.Parent then 137 else 125) then
            if garden.Parent then garden.Parent=nil end
            if visible then hide() end
            previous=0
            return
        end
        if not garden.Parent then garden.Parent=root end
        local close=enabled and R.near(a,R.radius)
        if signal~=previous then
            local count=if signal<0 then 3 elseif signal==3 then 0 else signal
            for i,r in rocks do
                local on=i<=count
                r.p.Color=Color3.fromHex(if on then "FFB01C" elseif signal==3 then "594753" else "97756A")
                r.m:PivotTo(r.cf*C(0,if on then -.45 else 0,0))
                if on and i>previous and previous>=0 then r.e:Emit(12) end
            end
            if count>0 and close and previous>=0 then
                note.PlaybackSpeed=({1,1.26,1.5})[count]
                note:Play()
            end
            if signal<0 then won=false end
            previous=signal
        end
        if signal>=0 then
            if visible then hide() end
            if signal>0 and signal<3 and not kid then prepare(signal==2) end
            return
        end
        prepare(true)
        if not visible then stage.Parent=root;visible=true end
        local t=math.max(0,(tick+signal)/60)
        local u=t-R.reveal
        local phase=u*pi*2.5
        local hop=math.abs(sin(phase))
        local fall=ramp((u-7)*2)-ramp((u-8.35)*1.8)
        local sink=10*(1-ramp(t/1.65))^2+10*ramp(u-19)^2
        queen:PivotTo(C(R.x,hop*.94-sink,R.z)*A(0,.32*sin(phase/2),.14*sin(phase)-fall*.25))
        if u>=2 then
            if not kid.Parent then kid.Parent=stage end
            local enter=ramp((u-2)/1.65)
            local tumble=ramp((u-7)*2)
            local y=.52*math.abs(sin(phase-.65))*(1-fall)+fall*1.47+sin(tumble*pi)*1.48
            kid:PivotTo(C(R.x+6*enter+fall*1.55,y-sink,R.z-4+6*enter)
                *C(0,1.8*(1-fall),0)*A(0,.21*sin(phase),.19*sin(phase-.65)*(1-fall)-fall*pi/2)*C(0,-1.8,0))
        elseif kid.Parent then kid.Parent=nil end
        for i,p in rain do
            local h=(i*.618-t*.55)%1
            local r=5+i%5
            p.CFrame=C(R.x+r*sin(i*4),h*16,R.z+r*cos(i*4))*A(t*3,0,i+t*4)
        end
        for _,m in hats do m.used=false end
        for _,b in list do
            if b.id==0 or b.egg or b.defeat>0 or not R.near(b,R.radius) then continue end
            local hat=hats[b.i]
            if not hat then
                local m=model(nil,"Corona")
                crown(m,0,.78,5)
                m.WorldPivot=CFrame.identity
                hat={m=m}
                hats[b.i]=hat
            end
            hat.used=true
            hat.m:PivotTo(C(b.x,b.y+4.4,b.z))
            if not hat.m.Parent then hat.m.Parent=stage end
        end
        for _,hat in hats do if not hat.used then hat.m.Parent=nil end end
        won=won or earned
        local step=math.floor(u*5)
        if step~=beat then
            if t<1.6 then dust:Emit(7) elseif step%2==0 then glitter:Emit(7) end
            if close then
                if step==-10 or step==38 then boom:Play() end
                if beat< -4 and step>=-4 and step<0 and voice then voice:Play() end
                if step==35 or step==45 then squeak:Play() end
                if step>=5 and step<95 and volume>0 then
                    local pitch=melody[step%#melody+1]
                    if pitch>0 then note.PlaybackSpeed=pitch;note.Volume=.5*volume;note:Play() end
                end
            end
            beat=step
        end
        if close and u>=-.8 and (u<4 or (won and u<6.5)) then
            local title=if u<1.8 then '✦  SU MAJESTAD  ✦\nAMANDA PATATA'
                elseif u<4 then 'La primera de su nombre,\nreina de los tubérculos'
                else '¡Patata dorada!\nNuevo adorno para tu nido'
            if banner.Text~=title then banner.Text=title end
            banner.Visible=true
        else banner.Visible=false end
        if close then return if u<1 then .02 else .28, .14*(1-ramp(t/1.7)) end
    end
end
