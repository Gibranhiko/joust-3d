-- Local feedback only. Reuse all emitters, including for remote riders.
local Effects={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local hex=Color3.fromHex
local colors={hex("43FFF3"),hex("FF652C"),hex("FFD328")}
Effects.colors=colors
local white=hex("FFF7CC")
local function anchor(hub,pos)
    local a=Instance.new("Attachment")
    a.Position=pos
    a.Parent=hub
    return a
end
local function emitter(parent,smoke,size,life,speed)
    local p=Instance.new("ParticleEmitter")
    p.Texture=if smoke then "rbxasset://textures/particles/smoke_main.dds" else "rbxasset://textures/particles/sparkles_main.dds"
    p.Rate=0
    p.Lifetime=NumberRange.new(life*.65,life)
    p.Speed=NumberRange.new(speed*.55,speed)
    p.SpreadAngle=Vector2.new(180,180)
    p.LightEmission=if smoke then .12 else .72
    p.Size=NumberSequence.new(size,if smoke then size*1.6 else .03)
    p.Transparency=NumberSequence.new(if smoke then .18 else 0,1)
    p.Rotation=NumberRange.new(-180,180)
    p.RotSpeed=NumberRange.new(-140,140)
    p.Parent=parent
    return p
end
local function ribbon(a,b)
    local t=Instance.new("Trail")
    t.Attachment0,t.Attachment1=a,b
    t.Enabled=false
    t.LightEmission=.34
    t.FaceCamera=true
    t.Lifetime=.19
    t.MinLength=.055
    t.Transparency=NumberSequence.new(.17,1)
    t.WidthScale=NumberSequence.new(1,0)
    t.Parent=a
    return t
end
function Effects.new(root,part,sim)
    local hub=part(root,"Block",V(.1,.1,.1),C(),"FFFFFF")
    hub.Name="Viento"
    hub.Transparency=1
    hub.CastShadow=false
    local feet=anchor(hub,V(0,.25,0))
    local center=anchor(hub,V(0,1.25,0))
    local dust=emitter(feet,true,.68,.32,2)
    local bubbles=emitter(feet,false,.32,.74,3)
    bubbles.Color=ColorSequence.new(hex("A6F8FF"))
    bubbles.SpreadAngle=Vector2.new(30,30)
    bubbles.Acceleration=V(0,6,0)
    local nextBubble=0
    dust.Color=ColorSequence.new(hex("FFE4AD"))
    dust.SpreadAngle=Vector2.new(62,62)
    local cloud=emitter(center,true,2.35,.36,7)
    local spark=emitter(center,false,1.28,.53,10)
    local feather=emitter(center,true,.49,.6,7)
    feather.Squash=NumberSequence.new(1.4)
    feather.Acceleration=V(0,-10,0)
    feather.Color=ColorSequence.new(white)
    local flame=emitter(center,false,1.6,.32,4)
    flame.Acceleration=V(0,13,0)
    flame.Color=ColorSequence.new(white,colors[2])
    local tail=ribbon(anchor(hub,V(-.65,1.3,0)),anchor(hub,V(.65,1.3,0)))
    local wings,spirals,marks={},{},{}
    for i,side in {-1,1} do
        local x=side*1.58
        wings[i]=ribbon(anchor(hub,V(x,1.32,0)),anchor(hub,V(x,1.55,0)))
        local spin=ribbon(anchor(hub,V()),anchor(hub,V()))
        spin.Color=ColorSequence.new(hex("00CECE"),colors[1])
        spin.Lifetime=.22
        spirals[i]=spin
        for j=1,2 do
            local m=part(root,"Block",V(.16,.5,.17),C(),"FFFFFF",Enum.Material.Neon)
            m.CastShadow=false
            m.Transparency=1
            table.insert(marks,m)
        end
    end
    local wave=part(root,"Cylinder",V(.04,1,1),C(),"FFFFFF",Enum.Material.Neon)
    wave.CastShadow=false
    wave.Transparency=1
    local since,phase,span=nil,0,6
    local impacts,strikes,casts
    local function impact(base,now,color,radius)
        span=if radius then radius*2-1 else 6
        since=now
        wave.CFrame=base*C(0,.26,0)*R(0,0,math.pi/2)
        wave.Color=color
    end
    -- Emit from the outside of the rider, so sparks are visible while standing still.
    local aura=anchor(hub,V(0,2,0))
    local glow=emitter(aura,false,1.35,.44,6)
    glow.SpreadAngle=Vector2.zero
    glow.EmissionDirection=Enum.NormalId.Front
    glow.LockedToPart=true
    local loot,stage,escapes,bugs
    local prev,beat,reward,egg,meteor,active,run,glide,origin
    local reduced=false
    local function sleep()
        for _,p in {dust,cloud,spark,feather,flame,glow,bubbles} do p.Rate=0;p:Clear() end
        for _,t in {tail,wings[1],wings[2],spirals[1],spirals[2]} do t.Enabled=false;t:Clear() end
        for _,m in marks do m.Transparency=1 end
        wave.Transparency=1
        impacts,strikes,casts,bugs=nil,nil,nil,nil
        since,prev,beat,reward,egg,meteor=nil,nil,nil,nil,nil,nil
        active,run,glide,origin,loot,stage=nil,nil,nil,nil,nil,nil
    end
    local function burst(color,n)
        spark.Color=ColorSequence.new(white,color)
        spark:Emit(if reduced then math.ceil(n*.35) else n)
    end
    local function rebirth(base)
        hub.CFrame=base
        cloud:Emit(7)
        feather:Emit(14)
        burst(hex("6EFFD3"),20)
    end
    local function update(a,base,now,dt,middle)
        if reduced~=middle then sleep();reduced=middle end
        if a.wet>0 and now>=nextBubble then
            bubbles:Emit(if middle then 1 else 3)
            nextBubble=now+.12
        end
        local power=a.power
        local tint=colors[power] or hex("72FFC9")
        if bugs and a.bugs>bugs then
            impact(base,now,hex("82FFD9"))
            feather:Emit(8)
        end
        bugs=a.bugs
        if loot and loot~=a.loot then burst(if a.prize==2 then colors[3] else hex("50DFFF"),if a.prize==2 then 21 else 8) end
        loot=a.loot
        local level=if not a.egg and a.primed then 1 else 0
        if stage~=level or prev~=power then
            glow.Color=ColorSequence.new(colors[3],white)
            glow.Rate=level*(if reduced then 6 else 26)
            if level==1 and stage==0 then burst(colors[3],12) end
            stage=level
        end
        if level>0 then
            local offset=V(1.85*math.cos(now*7),1.2*math.sin(now*4),1.85*math.sin(now*7))
            aura.CFrame=C(V(0,2,0)+offset,V(0,2,0))
        end
        local action=if a.egg then "egg" elseif a.meteor then "fire"
            elseif a.boost>0 then "boost" elseif a.dive then "dive" else "idle"
        local changed=prev~=power or egg~=a.egg
        local jump=origin and (origin-base.Position).Magnitude>8
        hub.CFrame=base
        if changed or jump then
            for _,t in wings do t:Clear() end
            for _,t in spirals do t:Clear() end
            tail:Clear()
            flame:Clear()
            if prev and prev~=0 and not egg and prev~=power then burst(colors[prev],8) end
            for _,t in spirals do t.Enabled=not a.egg and power==1 end
            for _,m in marks do
                m.Transparency=if a.egg or power<2 then 1 else 0
                m.Color=tint
                m.Size=if power==2 then V(.26,.58,.27) else V(.16,.57,.2)
            end
        end
        if impacts and a.impactId>impacts then
            burst(white,26)
            feather:Emit(8)
            impact(base,now,white,2.4)
        end
        if strikes and a.strike>strikes then
            burst(tint,if a.strong then 31 else 18)
            if power==3 then impact(base,now,tint,3.2) end
        end
        if casts and a.casts>casts and power<2 then
            impact(base,now,tint,sim.powerRange(power,a.strong))
        end
        impacts,strikes,casts=a.impactId,a.strike,a.casts
        if egg~=nil and egg~=a.egg then
            if a.egg then impact(base,now,white) end
            cloud:Emit(if a.egg then 18 else 6)
            feather:Emit(12)
            burst(if not a.egg and a.escaped~=escapes then colors[3] else white,14)
        end
        if reward and a.reward~=reward then
            burst(tint,28)
            feather:Emit(6)
        end
        if not reduced and beat and beat~=a.beat and not a.egg then feather:Emit(4) end
        if meteor and not a.meteor and not a.egg and a.knock==0 then
            impact(base,now,colors[2],sim.powerRange(2,a.strong))
            dust:Emit(14)
            burst(colors[2],26)
        end
        if since then
            local u=math.min(1,(now-since)/.22)
            local diameter=1+span*u*(2-u)
            wave.Size=V(.04,diameter,diameter)
            wave.Transparency=.58+.42*u
            if u>=1 then since=nil end
        end
        local speed2=a.vx*a.vx+a.vz*a.vz
        local running=a.ground and not a.egg and speed2>49
        if run~=running then dust.Rate=if running and not reduced then 12 else 0 end
        local fast=not a.egg and (a.dive or a.boost>0 or (not a.ground and speed2>138))
        if active~=action or changed or glide~=fast then
            if a.boost>0 or a.meteor then burst(tint,if a.strong then 24 else 12) end
            flame.Rate=if a.meteor then (if reduced then 20 else 68) elseif power==2 and not a.egg then 5 else 0
            tail.Color=ColorSequence.new(white,tint)
            tail.Enabled=not a.egg and (a.meteor or (power==3 and a.boost>0))
            for _,t in wings do
                t.Color=ColorSequence.new(if a.boost>0 or a.meteor then tint else white)
                t.Enabled=fast and not reduced
            end
        end
        if not a.egg then
            if power==1 then
                local r=if a.boost>0 then (if a.strong then 4 else 2.55) else 1.35
                phase=(phase+dt*(if a.boost>0 then 22 else 9))%(2*math.pi)
                for i,t in spirals do
                    local angle=phase+i*math.pi
                    local drop=if a.pulse then math.max(0,a.y-a.windY)*(if i==1 then .8 else .32) else 0
                    local p=V(math.cos(angle)*r,1.6+.6*math.sin(angle)-drop,math.sin(angle)*r)
                    t.Attachment0.Position=p
                    t.Attachment1.Position=p+V(0,.26,0)
                end
            elseif power>1 then
                for i,m in marks do
                    local side=if i<3 then -1 else 1
                    local j=i%2
                    if power==2 then
                        m.CFrame=base*C(side*(.67+j*.36),3.16-j*.29,0)*R(0,0,-side*(.34+j*.51))
                    else
                        m.CFrame=base*C(side*(1.12+j*.33),1.92+j*.32,.24+j*.18)*R(.55,0,-side*(.42+j*.72))
                    end
                end
            end
        end
        escapes=a.escaped
        prev,beat,reward,egg,meteor=power,a.beat,a.reward,a.egg,a.meteor
        active,run,glide,origin=action,running,fast,base.Position
    end
    local function splash(base,lava)
        hub.CFrame=base
        cloud:Emit(10)
        burst(hex(if lava then "FF6224" else "39E4FF"),32)
        if lava then flame:Emit(17) else bubbles:Emit(12);feather:Emit(12) end
    end
    return {splash=splash,land=function(force) dust:Emit(math.ceil(13*force)) end,sleep=sleep,rebirth=rebirth,update=update,destroy=function()
        wave:Destroy()
        hub:Destroy()
        for _,m in marks do m:Destroy() end
    end}
end
return Effects
