local Meadow=require(game:GetService("ReplicatedStorage"):WaitForChild("Eggbound"):WaitForChild("Meadow"))
local Dizzy=require(script.Parent:WaitForChild("Dizzy"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
return function(root,sim,part,model,bugs)
    local items=Meadow.new(sim).items
    local models,visible,legs={},{},{}
    local wings,stars,parts,alpha={},{},{},{}
    local lastMask,nextCull=nil,0
    local active,dizzy={},{}
    -- Build each visual once, when its area first becomes relevant.
    local function build(i,p)
        local m=model(nil,p.kind)
        parts[i]={}
        local function piece(shape,size,cf,color,bright,parent)
            local b=part(parent or m,shape,size,cf,color,if bright then Enum.Material.Neon else nil)
            b.CastShadow=false
            table.insert(parts[i],b)
            if shape=="Ball" then
                b.Size=Vector3.one
                local mesh=Instance.new("SpecialMesh")
                mesh.MeshType=Enum.MeshType.Sphere
                mesh.Scale=size
                mesh.Parent=b
            end
        end
        local function ball(x,y,z,w,h,d,color)
            piece("Ball",V(w,h,d),C(x,y,z),color)
        end
        if p.kind=="bug" then
            local ink="252039"
            ball(0,.38,0,1.92,.57,2.18,ink)
            ball(0,.7,.08,2.12,1.22,2.21,"EF2448")
            ball(0,.64,-.94,1.48,1.14,1.13,ink)
            legs[i]={model(m,"Paso A"),model(m,"Paso B")}
            for _,group in legs[i] do group.WorldPivot=C() end
            for side=-1,1,2 do
                ball(side*.32,.73,-1.43,.41,.51,.24,"FFF7DE")
                ball(side*.32,.72,-1.535,.22,.32,.12,ink)
                ball(side*.32-.042,.81,-1.59,.08,.09,.055,"FFFFFF")
                ball(side*.52,.53,-1.36,.22,.105,.12,"FF8691")
                ball(side*.56,1.42,-1.11,.22,.22,.22,ink)
                piece("Ball",V(.085,.58,.085),C(side*.45,1.2,-1.07)*R(-.18,0,-side*.43),ink)
                for j=-1,1 do
                    local group=legs[i][if (j==0)==(side==1) then 1 else 2]
                    local x=side*(1.24-.14*math.abs(j))
                    local knee=V(x,.41,j*.71)
                    local foot=V(x*1.09,.084,j*.81)
                    local function limb(a,b,w,color)
                        piece("Ball",V(w,w,(b-a).Magnitude+.09),CFrame.lookAt((a+b)*.5,b),color,false,group)
                    end
                    limb(V(side*.74,.28,j*.46),knee,.155,ink)
                    limb(knee,foot,.14,"453456")
                    piece("Ball",V(.26,.16,.34),C(foot)*R(0,side*.48,0),ink,false,group)
                    local z=j*.58
                    local y=.7+.61*math.sqrt(1-(.54/1.06)^2-(z/1.105)^2)
                    piece("Ball",V(.4,.096,.4),C(side*.54,y,z+.08)*R(j*.39,0,-side*.37),ink)
                end
            end
            for j=-2,2 do
                local a=j*.36
                piece("Ball",V(.066,.06,.51),C(0,.7+.61*math.cos(a),.08+1.1*math.sin(a))*R(a*.6,0,0),ink)
            end
            ball(-.29,1.28,-.17,.17,.07,.32,"FFB7A1")
        elseif p.sealed then
            piece("Block",V(3.2,2,2.6),R(.14,.4,.1),"514462")
            piece("Block",V(2.6,1.8,2.8),R(-.08,.92,-.12),"746391")
            for j=-1,1 do
                piece("Block",V(.24,.15,1.5),C(j*.31,1.04,j*.45)*R(0,.5,0),"FF964D",true)
            end
        elseif p.kind=="gem" then
            -- Diamond silhouette stays readable as it turns. Offset facets catch the light.
            for j=0,1 do
                piece("Block",V(1.62,1.62,.53),R(0,j*math.pi/2,math.pi/4),if j==0 then "FF950D" else "FFD533")
            end
            piece("Block",V(1.32,1.32,1.32),R(.615,0,.785),"FFCF25",true)
            if p.treasure then
                for j=-1,1,2 do piece("Block",V(.74,.74,.74),C(j*1.25,.6,0)*R(.615,0,.785),"94FFED",true) end
            end
            stars[i]=model(m,"Destello")
            stars[i].WorldPivot=C()
            for j=0,1 do
                piece("Ball",V(.14,.88,.14),R(0,0,j*math.pi/2),"FFFCC8",true,stars[i])
            end
        else
            wings[i]={}
            for side=-1,1,2 do
                local wing=model(m,"Ala")
                wing.WorldPivot=C()
                wings[i][side]=wing
                for j=0,2 do
                    piece("Ball",V(1.5-.28*j,.48,.37),C(side*(.65-.12*j),.32-.29*j,0)
                        *R(0,0,side*(.55-.16*j)),({"86F7FF","20C6FF","1571EB"})[j+1],j==0,wing)
                end
            end
            piece("Ball",V(.49,.64,.5),C(),"F0FFFF",true)
        end
        m.WorldPivot=C()
        models[i]=m
        m:PivotTo(C(p.x,if p.kind=="bug" then .1 else p.y,p.z)*R(0,i*.78,0))
    end
    return function(tick,mask,rider,stops)
        if mask~=lastMask or tick>=nextCull then
            nextCull=tick+12
            table.clear(active)
            for i,p in items do
                local d2=(p.x-rider.x)^2+(p.z-rider.z)^2
                local on=mask:byte(i)==49 and d2<(if p.kind=="bug" then 72^2 elseif p.kind=="gem" then 136^2 else 98^2)
                if on then
                    if not models[i] then build(i,p) end
                    table.insert(active,i)
                elseif not visible[i] then continue end
                if on~=visible[i] then
                    models[i].Parent=if on then root else nil
                    visible[i]=on
                    if not on then bugs[i]=nil end
                end
            end
            lastMask=mask
        end
        local eye=workspace.CurrentCamera.CFrame.Position
        local ray=V(rider.x,rider.y+1.9,rider.z)-eye
        local length=math.max(.01,ray:Dot(ray))
        for _,i in active do
            local p=items[i]
            -- Preserve full motion at stomping distance. Distant details update at 5 Hz.
            if (p.x-rider.x)^2+(p.z-rider.z)^2>35^2 and (tick//3+i)%4~=0 then continue end
            local m=models[i]
            if p.sealed then continue end
            if p.kind=="bug" then
                local stop=stops and stops[tostring(i)]
                local stunned=stop~=nil and tick<stop
                local x,z,t=Meadow.position(p,i,tick,stop)
                if stunned and not dizzy[i] then dizzy[i]=Dizzy(parts[i][1]) end
                if dizzy[i] then dizzy[i](stunned,1.73,tick/60) end
                bugs[i]=V(x,p.y,z)
                local yaw=math.atan2(-1.68*math.cos(t*.84),1.45*math.sin(t))
                local step=if stunned then math.sin(tick*.52) else math.sin(t*10)
                local base=C(x,.07,z)*R(0,yaw,0)
                m:PivotTo(base*C(0,.028*math.abs(step),0)*R(0,0,(if stunned then .24 else .038)*step))
                if (x-rider.x)^2+(z-rider.z)^2<35^2 then
                    for k,group in legs[i] do
                        local sign=if k==1 then 1 else -1
                        group:PivotTo(base*C(0,.13*math.max(0,sign*step),sign*.16*(if stunned then step else math.cos(t*10))))
                    end
                end
            else
                local offset=V(p.x,p.y,p.z)-eye
                local along=offset:Dot(ray)/length
                local hide=along>=0 and along<.88 and (offset-ray*along).Magnitude<2.65
                local fade=if hide then .92 else 0
                if alpha[i]~=fade then
                    for _,b in parts[i] do b.LocalTransparencyModifier=fade end
                    alpha[i]=fade
                end
                local t=tick/60+i*.53
                local base=C(p.x,p.y+.18*math.sin(t*3),p.z)
                if stars[i] then
                    m:PivotTo(base*R(0,t*1.65,0))
                    local u=math.max(0,math.sin(t*4))^4
                    stars[i]:PivotTo(base*C(.76*u,.98*u,0)*R(0,0,t))
                else
                    base*=R(0,math.atan2(eye.X-p.x,eye.Z-p.z),0)
                    local flap=.42*math.sin(t*8)
                    m:PivotTo(base)
                    for side,wing in wings[i] do wing:PivotTo(base*R(0,0,side*flap)) end
                end
            end
        end
    end
end
