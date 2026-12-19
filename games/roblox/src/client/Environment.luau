-- Static scenery. Keep playable surfaces aligned with Sim.floor.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local tau=math.pi*2
local function lighting()
    local light=game:GetService("Lighting")
    light.ClockTime=15
    light.Brightness=2.45
    light.ExposureCompensation=-.08
    light.Ambient=Color3.fromRGB(108,98,150)
    light.OutdoorAmbient=Color3.fromRGB(146,157,190)
    light.ColorShift_Top=Color3.fromRGB(152,123,98)
    light.FogColor=Color3.fromRGB(168,222,255)
    light.FogStart=68
    light.FogEnd=205
    local bloom=Instance.new("BloomEffect")
    bloom.Intensity,bloom.Size,bloom.Threshold=.19,19,1.28
    bloom.Parent=light
    local grade=Instance.new("ColorCorrectionEffect")
    grade.Contrast,grade.Saturation=.035,.045
    grade.Parent=light
end

return function(root,Sim,part,disc,model,floating,trees)
    lighting()
    local dz=Sim.valleyOffset
    local fallsZ=Sim.fallsZ
    local forest=Sim.forest
    local valley,geometry=require(script.Parent.Valley)(root,model,trees,floating,Sim)
    geometry=geometry or {}
    local skin=require(script.Parent.ShoreMesh)(Sim.routes,geometry)
    local trails={}
    local rng=Random.new(619)
    local function box(parent,x,y,z,w,h,d,color,angle,lean)
        return part(parent,"Block",V(w,h,d),C(x,y,z)*R(0,angle or 0,lean or 0),color)
    end
    local function tuft(parent,x,y,z,r,color)
        local p=part(parent,"Ball",V(r*2,r*1.6,r*2),C(x,y,z),color)
        p.CastShadow=false
        return p
    end
    local function island(x,y,z,r)
        local land=model(root,"Pradera")
        local pad=y>0
        local h=if pad then Sim.depth else 9
        disc(land,x,y-h*.65,z,r*.67,h*.72,"534670")
        if pad then disc(land,x,y-h*.36,z,r*.96,h*.53,"A7614C") end
        local n=if pad then 12 else 36
        for i=1,n do
            local a=i*tau/n
            local d=r*.755
            local depth=h*rng:NextNumber(.63,1.18)
            box(land,x+d*math.sin(a),y-(if pad then .56 else 3.6)-depth/2,z+d*math.cos(a),
                r*5.6/n,depth,r*.24,({"655582","845776","55476A"})[1+i%3],a,if pad then .23 else .10)
        end
        if pad then
            disc(land,x,y-.6,z,r,.65,"6CB24A")
            disc(land,x,y-.19,z,r,.38,"AFE76D")
        else
            disc(land,x,-7,z,r,5,"936148")
            if not skin(land,x,0,z,r*2,r*2,if x==0 then "77D366" else "FFE3A1",true) then
                disc(land,x,-.19,z,r,.38,"77D366")
            end
        end
        if pad then
            disc(land,x,y+.023,z,r*.76,.02,"8ED855").CastShadow=false
            disc(land,x,y+.047,z,r*.65,.02,"AFE76D").CastShadow=false
            table.insert(floating,{center=V(x,y-1.9,z),radius=r,parts=land:GetChildren()})
        end
    end
    box(root,0,-16.5,0,1460,1,1460,"126596")
    island(0,0,0,Sim.coast)
    island(Sim.routes.island.x,0,0,Sim.routes.island.r)
    for _,p in Sim.pads do
        if not valley then island(p.x,p.y,p.z,p.r) end
    end

    -- With open flight, keep decorative castles beyond the emergency boundary.
    for i=1,20 do
        local a=i*tau/20
        local x,z=math.sin(a)*(Sim.coast+43),math.cos(a)*(Sim.coast+43)
        if x>Sim.coast and math.abs(z)<60 then continue end
        local y=rng:NextNumber(-5,24)
        for j=-1,1 do
            tuft(root,x+j*8,y-math.abs(j)*2,z,if j==0 then 9 else 6,"FFFAFF")
        end
        if i%5==1 then
            x,z=math.sin(a)*(Sim.routes.limit+32),math.cos(a)*(Sim.routes.limit+32)
            local b=math.max(9,y+9)
            disc(root,x,b-3,z,11,5,"736086")
            disc(root,x,b,z,12,1.3,"9ED951")
            for j=-1,1 do
                local top=b+14-math.abs(j)*5
                local u=x+j*5
                disc(root,u,(b+top)/2,z,3,top-b,"FFE4AB")
                disc(root,u,top,z,3.6,1,"943C62")
                for k=1,4 do disc(root,u,top+k*1.4,z,4-.78*k,1.45,"FF5365") end
                tuft(root,u,top+6.8,z,.85,"FFBE36")
            end
        end
    end
    require(script.Parent.Courts)(root,Sim,model,disc,box,trees,geometry)
    local function sign(x,y,z,text,color,range)
        local post=box(root,x,y,z,.1,.1,.1,color)
        post.Transparency=1
        local board=Instance.new("BillboardGui")
        board.Size=UDim2.fromOffset(152,28)
        board.MaxDistance=range
        board.LightInfluence=0
        board.Parent=post
        local label=Instance.new("TextLabel")
        label.Size=UDim2.fromScale(1,1)
        label.Font=Enum.Font.GothamBold
        label.TextSize=14
        label.Text=text
        label.TextColor3=Color3.fromHex(color)
        label.BackgroundColor3=Color3.fromHex("192C49")
        label.BackgroundTransparency=.12
        label.Parent=board
        Instance.new("UICorner",label).CornerRadius=UDim.new(.5,0)
    end
    for _,zone in {Sim.duel,Sim.arena} do
        local easy=zone==Sim.duel
        local color=if easy then "FFD565" else "FF9064"
        sign(zone.x-9,5,zone.z+zone.r,if easy then "Duelo  ·  Fácil" else "Arena  ·  Libre",color,55)
    end
    local expedition=require(script.Parent.Expedition)(root,Sim.routes,part,disc,model,sign,trees,skin)
    local gates={}
    for i,gate in {Sim.portal,Sim.returnGate,Sim.routes.gate} do
        local level=gate.y or 0
        local outbound=i==1
        local color=if outbound then "FF4739" else "29EB99"
        local x,z=gate.x,gate.z
        local arch=model(root,"Portal")
        for side=-1,1,2 do
            box(arch,x+side*3.8,3.5,z,.74,7,.86,"483965",0,-side*.045)
            box(arch,x+side*3.7,1,z,1.18,1.9,1.2,color)
            tuft(arch,x+side*3.93,7,z,.67,color).Material=Enum.Material.Neon
            for j=1,3 do
                box(root,x+side*1.08,level+.18,z+(3-j*1.7)*(if outbound then 1 else -1),2.6,.06,.55,
                    "FFFABD",side*(if outbound then -.52 else .52)).Material=Enum.Material.Neon
            end
        end

        if level>0 then arch:PivotTo(arch:GetPivot()+V(0,level,0)) end
        disc(root,x,level+.11,z,gate.r,.08,color)
        local rotor=model(root,"Espiral")
        rotor.WorldPivot=C(x,level+4,z)
        local core=box(rotor,x,level+4,z,.1,.1,.1,color)
        core.Transparency=1
        local lamp=Instance.new("PointLight")
        lamp.Color=core.Color
        lamp.Range=13
        lamp.Parent=core
        for j=1,20 do
            local a=j*.64
            local radius=1+j*.11
            local dot=box(rotor,x+math.cos(a)*radius,level+4+math.sin(a)*radius,z,.18,.28+j*.025,.2,
                if j%4==0 then "FFF9CB" else color,0,a)
            dot.Material=Enum.Material.Neon
            dot.CastShadow=false
        end
        local pieces=arch:GetChildren()
        for _,p in rotor:GetChildren() do table.insert(pieces,p) end
        table.insert(trees,{center=V(x,level+4,z),radius=4.6,parts=pieces})
        gates[i]={rotor=rotor,light=lamp,base=rotor.WorldPivot}
        sign(x,level+9,z,if outbound then "Arena  ·  Combate" else "Volver al jardín",if outbound then "FFAC82" else "ABFFAA",(if outbound then 68 else 52))
    end
    sign(forest.x,9,forest.z,"Bosque de cerezos","FFA6CC",42)
    sign(0,17,fallsZ+2,"Cascadas","9FEAFF",50)
    sign(-81,21,123,"Ruta de altura","9FEAFF",36)
    sign(-6,4.85,124+dz,"Jardín de vuelo","ABFFAA",53)
    sign(-12,10,99+dz,"Islas flotantes","FFF29B",28)
    if not valley then
        for j=1,12 do
            local z=148+dz-j*4.5
            box(root,0,.052,z,5.6,.02,4.55,"FFDA8A").CastShadow=false
            if j<=3 then
                box(root,j*3,.055,144+dz-j*3.7,4,.02,5.5,"FFAD70",-.68).CastShadow=false
            end
        end
    end
    for i=1,30 do
        local a=tau*i/30
        local x,z=math.sin(a)*211,math.cos(a)*211
        if math.abs(x)<18 or (valley and z>150 and math.abs(x)<76) or Sim.routes.risk(x,z,10)~="" then continue end
        disc(root,x,.018,z,10,.022,if i%2==0 then "8BDD61" else "66C56B").CastShadow=false
        if valley then continue end
        local grove=model(root,"Jardín")
        box(grove,x,2,z,1,4,1,"915242",a,.13)
        tuft(grove,x,5,z,3,if i%3==0 then "FF8191" else "21AB82")
        tuft(grove,x+1.1,6.3,z,2,if i%3==0 then "FFB2BF" else "8AE160")
        table.insert(trees,{center=V(x,4,z),parts=grove:GetChildren()})
        for k=1,3 do
            tuft(root,x-3-k,.35,z+k%2,.54,if k==1 then "FFF1AE" else "FFA86C")
        end
    end
    -- Four landmarks surround the central meadow. Decorative surfaces stay below the reticle.
    for _,zone in {{forest.x,forest.z,42,"5DBA87"},{0,129,35,"FFD994"},{0,fallsZ+29,31,"53C4B0"}} do
        local x,z,r,tint=table.unpack(zone)
        disc(root,x,.016,z,r,.018,tint).CastShadow=false
    end
    for i=1,16 do
        local a=tau*i/16
        if valley then break end
        local tree=model(root,"Cerezo")
        local x,z=forest.x+math.sin(a)*27,forest.z+math.cos(a)*27
        box(tree,x,2,z,.8,4,.8,"844651",a,.15)
        tuft(tree,x,5,z,3.1,"F8769E")
        tuft(tree,x+1,6.6,z,2,"FFB5B7")
        table.insert(trees,{center=V(x,4,z),parts=tree:GetChildren()})
    end
    for side=-1,1,2 do
        for i=1,4 do
            local palm=model(root,"Palmera")
            local x,z=side*(16+i*2),53+dz+i*10
            box(palm,x,3,z,.85,6,.85,"A66038",0,side*.18)
            for j=1,5 do
                local a=j*tau/5
                box(palm,x-side+math.sin(a)*1.85,5.7,z+math.cos(a)*1.85,1.6,.55,5.4,"28AB72",a,.18)
            end
            table.insert(trees,{center=V(x,4,z),parts=palm:GetChildren()})
        end
    end
    -- A shared edge at each joint keeps the path continuous around turns.
    local function path(ax,az,bx,bz,w)
        table.insert(trails,{ax,az,bx,bz,w})
        local angle=math.atan2(bx-ax,bz-az)
        local d=math.sqrt((bx-ax)^2+(bz-az)^2)
        box(root,(ax+bx)/2,.048,(az+bz)/2,w,.018,d+.12,"F9C875",angle).CastShadow=false
        disc(root,bx,.049,bz,w*.5,.02,"F9C875").CastShadow=false
    end
    for side=-1,1,2 do
        for i=1,14 do
            path(side*(i-1)*10,4.8*math.sin((i-1)*.34),side*i*10,4.8*math.sin(i*.34),3.6)
        end
    end
    -- Paths converge from all eight home sites without routing through a warp.
    path(-54,201,54,201,4)
    for _,x in {-54,-18,18,54} do
        path(x,241,x,182,3.5)
    end
    path(-54,182,54,182,3.5)
    for _,route in {
        {{-54,182},{-48,144},{-81,123},{-122,98},{-147,65},{-142,0}},
        {{54,182},{78,126},{99,92},{124,63},{140,41}},
        {{-142,0},{-159,-105},{-90,-151},{0,-173}},
        {{140,0},{153,-102},{87,-153},{0,-173}},
    } do
        for j=2,#route do
            local a,b=route[j-1],route[j]
            path(a[1],a[2],b[1],b[2],3)
        end
    end
    for i=1,9 do
        local x=(i-5)*9
        local z=fallsZ+13+math.abs(x)*.23
        disc(root,x,.088,z,7,.02,"36BDC7").CastShadow=false
        disc(root,x,.114,z,5.9,.016,"54E2E3").CastShadow=false
        for k=-1,1 do
            box(root,x+k*2,.15,z+3*math.cos(i*k+1),1.6,.03,.18,"D2FFF1",k*.3).CastShadow=false
        end
    end
    for i=0,6 do
        disc(root,math.sin(i*1.8)*.64,.155,fallsZ+6+i*2.3,1.32,.14,"93A2A5").CastShadow=false
    end
    -- Broken bands of grass and a winding trail, below the landing indicator.
    for i=1,16 do
        local a=i*tau/16
        local d=if i%2==0 then 35 else 23
        disc(root,math.sin(a)*d,.022,math.cos(a)*d,rng:NextNumber(5,8),.01,
            if i%2==0 then "67C763" else "88DB67").CastShadow=false
    end
    for i=-21,37 do
        local z=34-i*5.4
        local x=math.sin(z*.14)*4
        local angle=math.atan(.56*math.cos(z*.14))
        path(x,z,math.sin((z-5.4)*.14)*4,z-5.4,4.9)
        for side=-1,1,2 do
            local p=box(root,x+side*3.2,.065,z,1.2,.05,.64,"FFE39A",angle+.25)
            p.CastShadow=false
        end
    end
    sign(-32,8,-28,"Ruinas del viento","FFF0B4",40)
    for i=1,68 do
        local a=tau*i/68
        local x,z=math.sin(a)*(Sim.coast-5),math.cos(a)*(Sim.coast-5)
        if z< -245 or (x>250 and math.abs(z)<19) then continue end
        local h=rng:NextNumber(3.5,7)
        if i%2==0 then
            local tree=model(root,"Arboleda")
            box(tree,x,h*.36,z,1,h*.75,1,"984D44",a,.12)
            local pink=i%8==0
            tuft(tree,x,h,z,2.6,if pink then "FF8994" else "23AB7B")
            tuft(tree,x-1.6,h-1,z+.4,1.8,if pink then "EA5577" else "198C7C")
            tuft(tree,x+.7,h+1.5,z,1.85,if pink then "FFB396" else "79D944")
            table.insert(trees,{center=V(x,h*.69,z),parts=tree:GetChildren()})
        else
            tuft(root,x,.4,z,2.1,"40B35D")
        end
    end
    for i=1,81 do
        local a,d=i*2.4,rng:NextNumber(9,196)
        local x,z=math.sin(a)*d,math.cos(a)*d
        if Sim.near(Sim.duel,x,z,1) or Sim.near(Sim.arena,x,z,1) then continue end
        if math.abs(x-4*math.sin(z*.14))<4 or z< fallsZ+18 or Sim.routes.risk(x,z,1)~="" then continue end
        box(root,x,.27,z,.26,.64,.19,"30AC59",a,.6).CastShadow=false
        tuft(root,x+.33,.43,z,.26,if i%2==0 then "FFFAEB" else "FFB52D")
        tuft(root,x-.34,.21,z+.32,.17,"FFF6C2")
    end

    require(script.Parent.Landscape)(Sim,trails)
    local foam,sprays={},{}
    local falls=model(root,"Cascadas")
    for i=-4,4 do
        if math.abs(i)<=1 then continue end
        local h=16-math.abs(i)*2+rng:NextNumber(-1,1)
        local x=i*3.65
        box(falls,x,h/2,fallsZ,4,h,6,if i%2==0 then "665982" else "79628C",i*.05)
        box(falls,x,h,fallsZ,4.2,.85,6.3,"9CDD50",i*.05)
    end
    local veil=box(falls,0,6,fallsZ+4.1,7,12,.18,"69E8FF")
    veil.Transparency=.62
    veil.CastShadow=false
    for side=-1,1,2 do
        local x=side*6.5
        disc(root,x,.133,fallsZ+7,6.8,.015,"36C9CC").CastShadow=false
        disc(root,x,.158,fallsZ+7,5.8,.022,"35DFEB").CastShadow=false
        for j=-2,2 do
            local h=13.5-j*j*.48
            local u=x+j*1.23
            box(falls,u,h*.5,fallsZ+4,1.27,h,2.7,if j%2==0 then "3DDCFF" else "40C6F1")
            box(falls,u-.36,h*.5,fallsZ+5.4,.13,h,.1,"A8FAFF").CastShadow=false
            local crest=tuft(falls,u,.38,fallsZ+6,.95,"EAFFFF")
            table.insert(foam,{part=crest,base=crest.CFrame})
            tuft(falls,u+.45,.18,fallsZ+6.75,.58,"B6FFFB")
        end
        local lip=box(falls,x,11,fallsZ+5.68,5.8,.1,.1,"FFFFFF")
        lip.Transparency=1
        local spray=Instance.new("ParticleEmitter")
        spray.Texture="rbxasset://textures/particles/sparkles_main.dds"
        spray.EmissionDirection=Enum.NormalId.Bottom
        spray.Orientation=Enum.ParticleOrientation.VelocityParallel
        spray.Squash=NumberSequence.new(-1.45)
        spray.Rate=26
        spray.Speed=NumberRange.new(12,15)
        spray.Lifetime=NumberRange.new(.68,.76)
        spray.Size=NumberSequence.new(.82)
        spray.LightEmission=.7
        spray.Enabled=false
        spray.Parent=lip
        table.insert(sprays,spray)
    end
    return falls:GetChildren(),geometry or {},function(pos,now)
        expedition(pos,now)
        local near=(pos.Z-fallsZ)^2+pos.X^2<65^2
        if sprays[1].Enabled~=near then
            for _,spray in sprays do spray.Enabled=near end
        end
        if near then
            for k,w in foam do
                w.part.CFrame=w.base*C(0,.22*math.sin(k*3+now*5),.23*math.cos(now*4+k))
            end
        end
        for _,gate in gates do
            local d=(gate.base.Position-pos).Magnitude
            local on=d<55
            if gate.light.Enabled~=on then gate.light.Enabled=on end
            if on then
                gate.light.Brightness=1.65+.75*math.sin(now*4)
                gate.rotor:PivotTo(gate.base*R(0,0,now*2))
            end
        end
    end
end
