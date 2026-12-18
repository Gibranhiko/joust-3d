local Meadow=require(game:GetService("ReplicatedStorage"):WaitForChild("Eggbound"):WaitForChild("Meadow"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
return function(root,sim,part,model,bugs)
    local items=Meadow.new(sim).items
    local models,visible={},{}
    local lastMask,nextCull=nil,0
    for i,p in items do
        local m=model(nil,p.kind)
        local function piece(shape,size,cf,color,bright)
            local b=part(m,shape,size,cf,color,if bright then Enum.Material.Neon else nil)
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
            ball(0,.31,0,2.1,.56,2.32,"252039")
            ball(0,.64,0,2.13,1.14,2.14,"FA3044")
            ball(0,.57,-.98,1.48,1.05,1.15,"29243E")
            piece("Block",V(.075,.075,1.26),C(0,1.16,.04),"38223F")
            for side=-1,1,2 do
                ball(side*.32,.68,-1.47,.38,.46,.25,"FFF7DE")
                ball(side*.32,.68,-1.58,.19,.27,.1,"1B1A32")
                ball(side*.52,1.25,-1.04,.22,.22,.22,"35203D")
                piece("Block",V(.07,.44,.07),C(side*.44,1.06,-1.04)*R(0,0,-side*.38),"29243E")
                for j=-1,1 do
                    ball(side*.91,.25,j*.61,.41,.32,.34,"29243E")
                    ball(side*.55,if j==0 then 1.1 else .99,j*.57,.39,.15,.39,"31223E")
                end
            end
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
                m:PivotTo(C(x,.08+.045*math.abs(math.sin(t*9)),z)*R(0,yaw,.06*math.sin(t*9)))
            else
                m:PivotTo(C(p.x,p.y+.2*math.sin(tick/24),p.z)*R(0,tick/40,0))
            end
        end
    end
end
