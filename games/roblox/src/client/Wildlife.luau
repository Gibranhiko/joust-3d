local Meadow=require(game:GetService("ReplicatedStorage"):WaitForChild("Eggbound"):WaitForChild("Meadow"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
return function(root,sim,part,model,bugs)
    local items=Meadow.new(sim).items
    local models,visible,legs={},{},{}
    local lastMask,nextCull=nil,0
    for i,p in items do
        local m=model(nil,p.kind)
        local function piece(shape,size,cf,color,bright,parent)
            local b=part(parent or m,shape,size,cf,color,if bright then Enum.Material.Neon else nil)
            b.CastShadow=false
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
        elseif p.kind=="gem" then
            piece("Block",V(1.42,1.42,1.42),R(.62,.24,.78),"008CD9")
            piece("Block",V(1.28,1.28,1.28),C(0,.22,0)*R(.62,.24,.78),"59FFFF",true)
            ball(-.28,.66,-.55,.29,.42,.24,"FFFFFF")
        else
            for j=0,2 do
                piece("Ball",V(.52,1.8-j*.31,.44),C(.31*j,.2-j*.16,0)*R(0,0,.55-j*.25),"FFAC12")
            end
            piece("Ball",V(.23,1.32,.35),C(.07,.2,0)*R(0,0,.55),"FFF291",true)
        end
        m.WorldPivot=C()
        models[i]=m
        m:PivotTo(C(p.x,if p.kind=="bug" then .1 else p.y,p.z)*R(0,i*.78,0))
    end
    return function(tick,mask,rider)
        if mask~=lastMask or tick>=nextCull then
            nextCull=tick+12
            for i,m in models do
                local p=items[i]
                local d2=(p.x-rider.x)^2+(p.z-rider.z)^2
                local on=mask:byte(i)==49 and (p.kind=="gem" or d2<(if p.kind=="bug" then 72^2 else 98^2))
                if on~=visible[i] then
                    m.Parent=if on then root else nil
                    visible[i]=on
                    if not on then bugs[i]=nil end
                end
            end
            lastMask=mask
        end
        for i,p in items do
            if not visible[i] or p.kind=="wing" then continue end
            -- Preserve full motion at stomping distance. Distant details update at 5 Hz.
            if (p.x-rider.x)^2+(p.z-rider.z)^2>35^2 and (tick//3+i)%4~=0 then continue end
            local m=models[i]
            if p.kind=="bug" then
                local x,z=Meadow.position(p,i,tick)
                bugs[i]=V(x,p.y,z)
                local t=tick/60+i*2
                local yaw=math.atan2(-1.68*math.cos(t*.84),1.45*math.sin(t))
                local step=math.sin(t*10)
                local base=C(x,.07,z)*R(0,yaw,0)
                m:PivotTo(base*C(0,.028*math.abs(step),0)*R(0,0,.038*step))
                if (x-rider.x)^2+(z-rider.z)^2<35^2 then
                    for k,group in legs[i] do
                        local sign=if k==1 then 1 else -1
                        group:PivotTo(base*C(0,.13*math.max(0,sign*step),sign*.16*math.cos(t*10)))
                    end
                end
            else
                m:PivotTo(C(p.x,p.y+.2*math.sin(tick/24),p.z)*R(0,tick/40,0))
            end
        end
    end
end
