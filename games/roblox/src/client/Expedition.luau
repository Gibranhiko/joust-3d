-- Local art for route geometry. Sleep whole landmarks outside the fog.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local tau=2*math.pi
local neon=Enum.Material.Neon
return function(root,map,part,disc,model,sign,trees,skin)
    local zones,emitters={},{}
    local function zone(name,x,z,r)
        local group=model(root,name)
        table.insert(zones,{group=group,x=x,z=z,r=r})
        return group
    end
    local function motes(group,x,y,z,w,d,color,rate,life,down)
        local base=part(group,"Block",V(w,.1,d),C(x,y,z),color)
        base.Transparency=1
        local fx=Instance.new("ParticleEmitter")
        fx.Texture="rbxasset://textures/particles/sparkles_main.dds"
        fx.Color=ColorSequence.new(Color3.fromHex(color))
        fx.LightEmission=.95
        fx.Size=NumberSequence.new(if down then .5 else .34)
        fx.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.2,.1),NumberSequenceKeypoint.new(.8,.2),NumberSequenceKeypoint.new(1,1)})
        fx.Lifetime=NumberRange.new(life)
        fx.Rate=rate
        fx.Speed=if down then NumberRange.new(12,16) else NumberRange.new(.5,1.5)
        fx.SpreadAngle=Vector2.new(16,16)
        if down then
            fx.EmissionDirection=Enum.NormalId.Bottom
            fx.Orientation=Enum.ParticleOrientation.VelocityParallel
            fx.Squash=NumberSequence.new(-1.65)
        end
        fx.Enabled=false
        fx.Parent=base
        table.insert(emitters,{fx=fx,x=x,z=z})
        return fx
    end
    local function crystals(group,x,y,z,k,tint)
        local tip
        for j=-1,1 do
            local s=k*(if j==0 then 1 else .64)
            local stem=C(x+j*k*.74,y+s*1.1,z)*R(.09,.6,-j*.36)
            part(group,"Block",V(s,2.2*s,s),stem,tint).CastShadow=false
            tip=part(group,"Block",V(.8*s,.8*s,.8*s),stem*C(0,1.06*s,0)*R(.62,0,.79),tint,neon)
            tip.CastShadow=false
        end
        return tip
    end
    local vents={}
    local function steam(m,x,z,hot)
        local fx=motes(m,x,.48,z,2,2,if hot then "9B6575" else "D3FAFF",if hot then 2 else 6,1.28,false)
        fx.Texture="rbxasset://textures/particles/smoke_main.dds"
        fx.Size=NumberSequence.new(.5,if hot then 4 else 2.6)
        fx.LightEmission=.18
        fx.Transparency=NumberSequence.new(.68,1)
        fx.Speed=NumberRange.new(1.5,3.2)
    end
    local function caldera(m,p)
        disc(m,p.x,.035,p.z,p.r+1.55,.05,"542939").Material=Enum.Material.Basalt
        disc(m,p.x,.08,p.z,p.r,.15,"FF6222").Material=Enum.Material.CrackedLava
        local rng=Random.new(459)
        for j=1,32 do
            local rim=C(p.x,0,p.z)*R(0,tau*j/32,0)
            part(m,"Block",V(7.4,rng:NextNumber(.5,1.6),2.3),
                rim*C(0,-.16,p.r+1.2)*R(.1,.12,.08),"532F45",Enum.Material.Basalt).CastShadow=false
            local length=rng:NextNumber(2.2,6)
            local start=rim*C(0,.185,rng:NextNumber(7,29))*R(0,rng:NextNumber(-1,1),0)
            for k=1,3 do
                local size=length/k
                part(m,"Block",V(.38/k,.055,size),start*C(0,0,-size/2),
                    if k==1 then "FF5920" else "FFB133",neon).CastShadow=false
                start=start*C(0,0,-size)*R(0,rng:NextNumber(-1.2,1.2),0)
            end
        end
        for j=1,7 do
            local a=tau*j/7
            local x,z=p.x+math.sin(a)*21,p.z+math.cos(a)*21
            local bubble=part(m,"Ball",V(1.6,1.6,1.6),C(x,0,z),"FFAB21",neon)
            bubble.CastShadow=false
            local fx=motes(m,x,.45,z,.35,.35,"FFBA37",0,.85,false)
            fx.Speed=NumberRange.new(6,12)
            fx.Acceleration=V(0,-24,0)
            fx.SpreadAngle=Vector2.new(34,34)
            table.insert(vents,{p=bubble,x=x,z=z,fx=fx})
            if j%2==0 then steam(m,x,z,true) end
        end
    end
    local function pool(m,p)
        disc(m,p.x,-3.95,p.z,p.r+.3,.16,"278AB6")
        disc(m,p.x,-3.8,p.z,p.r*.74,.14,"245A9A")
        for i=1,16 do
            local a=tau*i/16
            local radius=p.r*(.89+.05*math.sin(i*4))
            local cf=C(p.x+math.sin(a)*radius,-.8,p.z+math.cos(a)*radius)*R(0,a,.15)
            part(m,"Block",V(1.8,.92,1.6),cf,"539DA9",Enum.Material.Slate).CastShadow=false
        end
    end
    local ripples={}
    local function ripple(group,size,cf,tint)
        local piece=part(group,"Block",size,cf,tint)
        piece.CastShadow=false
        table.insert(ripples,{part=piece,base=cf})
    end
    for _,h in map.hills do
        local hill=zone("Loma",h[1],h[2],160+h[3])
        local p=part(hill,"Block",V(1,1,1),C(h[1],-1.5*h[4],h[2]),if h[4]>12 then "64B769" else "91DF6A")
        p.Transparency=0
        local mesh=Instance.new("SpecialMesh",p)
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Scale=V(2.5*h[3],5*h[4],2.5*h[3])
    end
    for _,p in map.pools do
        local hot=p.kind=="lava"
        local m=zone(if hot then "Caldera" else "Poza",p.x,p.z,p.r+142)
        if hot then caldera(m,p) else pool(m,p) end
        motes(m,p.x,.3,p.z,p.r,p.r,if hot then "FFB329" else "57F3FF",9,1.6,false)
        if hot then
            sign(p.x,6,p.z+p.r+3,"Caldera  ·  Evita la lava","FFAF74",64)
            for i=1,12 do
                local t=tau*i/12
                if math.abs(math.sin(t))>.4 then
                    crystals(m,p.x+math.sin(t)*36,0,p.z+math.cos(t)*36,1.5,"FF743A")
                end
            end
        elseif p.x>170 then sign(p.x,4,p.z+9,"Agua profunda","92EDFF",37) end
    end
    local shore=zone("Costa",0,0,430)
    -- Shallow bands meet the foam, with the same waterline as the simulation.
    local function shallows(parent,x,r)
        for i,tint in {"48D5DD","53DFD9","72E8D1"} do
            disc(parent,x,-15+i*1.45,0,r+({27,14,5})[i],.025,tint).CastShadow=false
        end
    end
    shallows(shore,0,map.coast)
    for j=1,72 do
        local t=j*tau/72
        local a=C(0,map.sea,0)*R(0,t,0)
        ripple(shore,V(19,.1,1.4),a*C(0,0,261.5+math.sin(t*16)),"D0FFFF")
    end
    local sky=zone("Isla Perdida",526,0,310)
    shallows(sky,map.island.x,map.island.r)
    if not skin(sky,526,.08,0,220,220,"80D467",true) then
        disc(sky,526,.06,0,110,.05,"80D467")
    end
    for j=1,42 do
        local t=j*tau/42
        ripple(sky,V(14,.1,1.2),C(526,map.sea,0)*R(0,t,0)*C(0,0,127),"D0FFFF")
    end
    local function caveFloor(parent,x,y,z,w,d,tint)
        if not skin(parent,x,y,z,w,d,tint,false) then
            part(parent,"Block",V(w,.06,d),C(x,y-.03,z),tint)
        end
    end
    caveFloor(sky,504,.125,-6.5,48,91,"514270")
    caveFloor(sky,564.5,.125,-30.5,73,43,"544674")
    -- A trail gives the two blind turns a destination even from ground level.
    for _,p in {{506,35},{506,30},{505,25},{504,22},{504,-23},{504,-29},{504,-35},
        {506,-41},{512,-44},{520,-44},{526,-42},{532,-38},{566,-18},{572,-15},{578,-15},{584,-16},
        {595,-24},{599,-30},{605,-30},{611,-30}} do
        disc(sky,p[1],.16,p[2],1.18,.035,"7068AF").CastShadow=false
        disc(sky,p[1],.19,p[2],.53,.02,"9BCBE9").CastShadow=false
    end
    for _,x in {498,514} do
        part(sky,"Block",V(4,19,1),C(x,9.5,44),"57D9F5").Transparency=.22
        motes(sky,x,18,45,4,1,"C4FFFF",18,1.3,true)
        steam(sky,x,45,false)
    end
    for j=1,12 do
        local x,z=if j<7 then 483 else 530+j*5,if j<7 then 37-j*13 else -49
        local tip=crystals(sky,x,.15,z,1.45,"68E6FF")
        if j==2 or j==5 or j==9 then
            local light=Instance.new("PointLight",tip)
            light.Range,light.Brightness,light.Color=23,1.65,Color3.fromHex("51CFFF")
            light.Shadows=false
        end
        motes(sky,x,1,z,8,8,"92FFFF",3,2.4,false)
    end
    crystals(sky,595,.15,-17,2.2,"FFAA43")
    sign(506,7,47,"Gruta del lago","A6FAFF",78)
    sign(590,5,-18,"Cristal ancestral","FFDA78",32)
    sign(451,4,2,"Rompe con Meteorito","FFB579",25)
    sign(455,10,-15,"Ruta a la cumbre","FFFFFF",48)
    sign(246,6,0,"Isla Perdida  →","A6FAFF",88)
    sign(418,8,0,"Isla Perdida","ABFFFF",96)
    for i=1,10 do
        local t=tau*i/10
        if math.sin(t)>-.8 then
            local x,z=418+math.sin(t)*18,math.cos(t)*18
            crystals(sky,x,0,z,1.5+.6*math.sin(i*4),if i%2==0 then "46EAFB" else "A989FF")
        end
    end
    for _,p in map.currents do
        local high=if p.x<0 then 16 else 23
        local m=zone("Corriente",p.x,p.z,115)
        motes(m,p.x,high,p.z,19,25,"E2FAFF",17,1.25,true)
        for _,side in {-1,1} do
            for j=1,2 do
                local cf=C(p.x,high-j*2,side*15)*R(0,math.pi/2,0)
                for dir=-1,1,2 do
                    part(m,"Block",V(1.7,.22,.26),cf*C(dir*.7,0,0)*R(0,0,dir*.56),"ACF5FF",neon).CastShadow=false
                end
            end
        end
    end
    local cave=zone("Gruta",28,-216,192)
    -- Two adjoining stone floors, with an inlaid route to the crystal chamber.
    caveFloor(cave,0,.05,-214,26,58,"564E82")
    caveFloor(cave,43,.05,-231,60,24,"564E82")
    for _,p in {{0,-192},{0,-196},{0,-222},{5,-226},{10,-226},{19,-226},{23,-226},{51,-237},{56,-237},{60,-238}} do
        disc(cave,p[1],.06,p[2],1.15,.032,"8376AD").CastShadow=false
    end
    for j=1,8 do
        local x=if j<=4 then -10+j*4 else 20+(j-5)*14
        local z=if j<=4 then -192 else -241
        part(cave,"Block",V(1.35,2+j%3,1.35),C(x,11.9,z)*R(.3,j,.35),"595084").CastShadow=false
    end
    crystals(cave,57,0,-241,1.7,"7EACFF")
    crystals(cave,67,0,-241,1.25,"98EFFF")
    disc(cave,62,.08,-239,3,.08,"B390DE")
    disc(cave,62,.14,-239,2.5,.06,"7553A7")
    for _,b in map.blocks do
        local group=model(root,"Basalto de gruta")
        local size=V(b[2]-b[1],b[6]-b[5],b[4]-b[3])
        local pos=V(b[1],b[5],b[3])+size*.5
        local rock=part(group,"Block",size,C(pos),if b[5]>0 then "383256" else "494066")
        local pieces={rock}
        -- Break up long rock faces without changing the playable contour.
        if b[1]>400 and b[5]==0 and math.max(size.X,size.Z)>12 then
            local side=size.X<size.Z
            local count=math.floor(math.max(size.X,size.Z)/6)
            for j=1,count do
                local h=size.Y*(.47+.42*math.sin(j*2.3)^2)
                local d=((j-.5)/count-.5)*math.max(size.X,size.Z)
                local rib=part(group,"Block",if side then V(size.X+.7,h,5.6) else V(5.6,h,size.Z+.7),
                    C(pos.X+(if side then 0 else d),h*.5,pos.Z+(if side then d else 0))*R(0,.08*math.sin(j),0),
                    if j%2==0 then "685883" else "584C76")
                table.insert(pieces,rib)
                local cap=part(group,"Block",V(rib.Size.X+.2,.6,rib.Size.Z+.2),rib.CFrame*C(0,h*.5,0),"609876")
                table.insert(pieces,cap)
            end
        end
        if b[5]>0 then
            table.insert(pieces,part(group,"Block",V(size.X,.16,size.Z),C(pos.X,b[6],pos.Z),"79CE74"))
        end
        table.insert(trees,{center=pos,radius=size.Magnitude*.5,parts=pieces})
    end
    for j=1,13 do
        local x,z=if j<=5 then (if j%2==0 then 11 else -11) else (j-6)*8,if j<=5 then -189-j*9 else (if j%2==0 then -241 else -221)
        local tip=crystals(cave,x,0,z,1.1+.4*math.sin(j),if j%2==0 then "7B6FFF" else "2FEADD")
        if j%3==1 then
            local lamp=Instance.new("PointLight")
            lamp.Color=Color3.fromHex(if j%2==0 then "9676FF" else "38FFEA")
            lamp.Brightness,lamp.Range=1.5,18
            lamp.Parent=tip
        end
    end
    motes(cave,0,1,-208,21,38,"FCFF81",8,3.4,false)
    motes(cave,39,1,-230,56,17,"FCFF81",12,3.4,false)
    sign(0,6,-195,"Gruta de luciérnagas","79FFEB",21)
    sign(61,6,-238,"Cámara de cristal","CFACFF",18)
    local nextUpdate,nextSearch=0,0
    local settings=UserSettings():GetService("UserGameSettings")
    local reduced=false
    local nearby={}
    return function(pos,now)
        if now<nextUpdate then return end
        nextUpdate=now+.10
        if now>=nextSearch then
            local quality=settings.SavedQualityLevel.Value
            reduced=quality>0 and quality<=3
            nextSearch=now+.5
            table.clear(nearby)
            for i,w in ripples do
                if (w.base.Position-pos).Magnitude<(if reduced then 40 else 78) then nearby[i]=w end
            end
        end
        for i,v in vents do
            if (pos.X-v.x)^2+(pos.Z-v.z)^2<(if reduced then 38^2 else 64^2) then
                local f=(now*.49+i*.382)%1
                if v.last and f<v.last then v.fx:Emit(if reduced then 2 else 6) end
                v.last=f
                v.p.CFrame=C(v.x,-.74+f*f,v.z)
                v.p.Color=Color3.fromRGB(255,108+f*94,25)
            end
        end
        for i,w in nearby do
            local t=now*2.8+i
            w.part.CFrame=w.base*C(0,.06*math.sin(t),.65*math.cos(t))
        end
        for _,s in zones do
            local on=(pos.X-s.x)^2+(pos.Z-s.z)^2<s.r^2
            if on~=s.on then s.on=on;s.group.Parent=if on then root else nil end
        end
        for _,s in emitters do
            local on=(pos.X-s.x)^2+(pos.Z-s.z)^2<(if reduced then 42^2 else 72^2)
            if s.fx.Enabled~=on then s.fx.Enabled=on end
        end
    end
end
