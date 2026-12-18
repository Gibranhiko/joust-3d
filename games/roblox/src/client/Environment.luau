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
        local h=if pad then 3.35 else 9
        disc(land,x,y-h*.65,z,r*.67,h*.72,"534670")
        disc(land,x,y-h*.36,z,r*.96,h*.53,"A7614C")
        local n=if pad then 12 else 36
        for i=1,n do
            local a=i*tau/n
            local d=r*.755
            local depth=h*rng:NextNumber(.63,1.18)
            box(land,x+d*math.sin(a),y-(if pad then .56 else 2.65)-depth/2,z+d*math.cos(a),
                r*5.6/n,depth,r*.24,({"655582","845776","55476A"})[1+i%3],a,.23)
        end
        disc(land,x,y-.6,z,r,.65,"6CB24A")
        disc(land,x,y-.19,z,r,.38,if pad then "AFE76D" else "77D366")
        if pad then
            disc(land,x,y+.023,z,r*.76,.02,"8ED855").CastShadow=false
            disc(land,x,y+.047,z,r*.65,.02,"AFE76D").CastShadow=false
            table.insert(floating,{center=V(x,y-1.9,z),radius=r,parts=land:GetChildren()})
        end
    end
    box(root,0,-10,0,700,1,700,"42CDE1")
    island(0,0,0,Sim.radius)
    for _,p in Sim.pads do island(p.x,p.y,p.z,p.r) end

    -- Distant cloud banks and little keeps beyond the playable rim.
    for i=1,20 do
        local a=i*tau/20
        local x,z=math.sin(a)*153,math.cos(a)*153
        local y=rng:NextNumber(-5,24)
        for j=-1,1 do
            tuft(root,x+j*8,y-math.abs(j)*2,z,if j==0 then 9 else 6,"FFFAFF")
        end
        if i%5==1 then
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
    -- Four landmarks surround the central meadow. Decorative surfaces stay below the reticle.
    for _,zone in {{-72,-5,34,"5DBA87"},{69,0,36,"AB7273"},{0,73,35,"FFD994"},{0,-77,31,"53C4B0"}} do
        local x,z,r,tint=table.unpack(zone)
        disc(root,x,.016,z,r,.018,tint).CastShadow=false
    end
    for i=1,16 do
        local a=tau*i/16
        local x,z=70+math.cos(a)*29,math.sin(a)*27
        local h=2+3*math.sin(i*4)^2
        local crag=model(root,"Basalto")
        box(crag,x,h/2,z,3.4,h,3.2,"51405F",a,.14)
        box(crag,x-.16,h*.82,z,3.46,.28,3.27,"FF773C",a,.14).Material=Enum.Material.Neon
        table.insert(trees,{center=V(x,h/2,z),parts=crag:GetChildren()})
        local tree=model(root,"Cerezo")
        x,z=-71+math.sin(a)*27,-5+math.cos(a)*27
        box(tree,x,2,z,.8,4,.8,"844651",a,.15)
        tuft(tree,x,5,z,3.1,"F8769E")
        tuft(tree,x+1,6.6,z,2,"FFB5B7")
        table.insert(trees,{center=V(x,4,z),parts=tree:GetChildren()})
    end
    for side=-1,1,2 do
        for i=1,4 do
            local palm=model(root,"Palmera")
            local x,z=side*(16+i*2),53+i*10
            box(palm,x,3,z,.85,6,.85,"A66038",0,side*.18)
            for j=1,5 do
                local a=j*tau/5
                box(palm,x-side+math.sin(a)*1.85,5.7,z+math.cos(a)*1.85,1.6,.55,5.4,"28AB72",a,.18)
            end
            table.insert(trees,{center=V(x,4,z),parts=palm:GetChildren()})
        end
    end
    for side=-1,1,2 do
        for i=1,13 do
            local x=side*(5+i*5)
            local z=4.8*math.sin(i*.34)
            box(root,x,.046,z,5.9,.015,3.2,"FFD17A",-side*.32*math.cos(i*.34)).CastShadow=false
        end
    end
    for i=1,9 do
        local x=(i-5)*10
        disc(root,x,.034,-93+math.abs(x)*.23,6,.02,"45CEE0").CastShadow=false
    end
    -- Broken bands of grass and a winding trail, below the landing indicator.
    for i=1,16 do
        local a=i*tau/16
        local d=if i%2==0 then 35 else 23
        disc(root,math.sin(a)*d,.022,math.cos(a)*d,rng:NextNumber(5,8),.01,
            if i%2==0 then "67C763" else "88DB67").CastShadow=false
    end
    for i=-11,23 do
        local z=34-i*5.4
        local x=math.sin(z*.14)*4
        local angle=math.atan(.56*math.cos(z*.14))
        box(root,x,.048,z,4.9,.015,6.6,"FFD17A",angle).CastShadow=false
        for side=-1,1,2 do
            local p=box(root,x+side*3.2,.065,z,1.2,.05,.64,"FFE39A",angle+.25)
            p.CastShadow=false
        end
    end
    disc(root,0,.066,0,8,.02,"FFD17A").CastShadow=false
    disc(root,0,.088,0,6,.02,"A3DF57").CastShadow=false
    for i=1,68 do
        local a=tau*i/68
        local x,z=math.sin(a)*Sim.radius,math.cos(a)*Sim.radius
        if z< -103 then continue end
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
        local a,d=i*2.4,rng:NextNumber(9,92)
        local x,z=math.sin(a)*d,math.cos(a)*d
        if math.abs(x-4*math.sin(z*.14))<4 or z< -88 then continue end
        box(root,x,.27,z,.26,.64,.19,"30AC59",a,.6).CastShadow=false
        tuft(root,x+.33,.43,z,.26,if i%2==0 then "FFFAEB" else "FFB52D")
        tuft(root,x-.34,.21,z+.32,.17,"FFF6C2")
    end

    local falls=model(root,"Cascadas")
    for i=-4,4 do
        local h=16-math.abs(i)*2+rng:NextNumber(-1,1)
        local x=i*3.65
        box(falls,x,h/2,-106,4,h,6,if i%2==0 then "665982" else "79628C",i*.05)
        box(falls,x,h,-106,4.2,.85,6.3,"9CDD50",i*.05)
    end
    for side=-1,1,2 do
        local x=side*6.5
        disc(root,x,.064,-99,6.8,.026,"36C9CC").CastShadow=false
        disc(root,x,.092,-99,5.8,.022,"35DFEB").CastShadow=false
        for j=-2,2 do
            local h=13.5-j*j*.48
            local u=x+j*1.23
            box(falls,u,h*.5,-102,1.27,h,2.7,if j%2==0 then "3DDCFF" else "40C6F1")
            box(falls,u-.36,h*.5,-100.6,.13,h,.1,"A8FAFF").CastShadow=false
            tuft(falls,u,.38,-100,.95,"EAFFFF")
        end
        local lip=box(falls,x,11,-100.32,5.8,.1,.1,"FFFFFF")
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
        spray.Parent=lip
    end
    return falls:GetChildren()
end
