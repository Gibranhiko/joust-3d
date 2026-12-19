-- All geometry is local. Only the confirmed escape counter authorizes a hatch.
local Shell={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local tints={Color3.fromHex('69EEDD'),Color3.fromHex('FF9469'),Color3.fromHex('FFE259')}
local cream,gold=Color3.fromHex("FFF2CD"),Color3.fromHex("FFCE58")
local eggMesh,dropMesh

-- Surface of revolution. The upper rings taper more sharply than the base.
local function profile(build,taper,n)
    local vertices,faces={},{}
    local function vertex(x,y,z)
        table.insert(vertices,x)
        table.insert(vertices,y)
        table.insert(vertices,z)
        return #vertices/3
    end
    local function tri(a,b,c)
        table.insert(faces,a)
        table.insert(faces,b)
        table.insert(faces,c)
    end
    local bottom=vertex(0,-1,0)
    for j=1,11 do
        local angle=j*math.pi/12
        local y=-math.cos(angle)
        local radius=math.sin(angle)*(1-taper*y)
        for k=0,n-1 do
            local t=k*2*math.pi/n
            vertex(radius*math.cos(t),y,radius*math.sin(t))
        end
    end
    local top=vertex(0,1,0)
    for k=0,n-1 do
        local a,b=k+2,(k+1)%n+2
        tri(bottom,a,b)
        for _=1,10 do
            tri(a,a+n,b)
            tri(b,a+n,b+n)
            a,b=a+n,b+n
        end
        tri(a,top,b)
    end
    return build({vertices=vertices,faces=faces})
end

function Shell.prepare(build)
    local ok,p=pcall(profile,build,.23,24)
    if not ok then return end
    eggMesh=p
    local ready,drop=pcall(profile,build,.81,12)
    if ready then dropMesh=drop end
end

-- Coordinates in shell radii. Lift each segment just above the curved surface.
local function point(x,y)
    local r=math.sqrt(1-y*y)*(1-.23*y)/1.025
    return V(x,y,math.sqrt(r*r-x*x)+.035)
end
local path={point(-.12,.86),point(.09,.65),point(-.2,.43),point(.06,.18),
    point(-.13,-.05),point(.21,-.32),point(-.1,-.55),point(.05,-.77)}

function Shell.new(root,model,part,sim)
    local shell=model(nil,"Cascarón")
    local function shape(mesh,color)
        if mesh then
            local p=mesh:Clone()
            p.Color=Color3.fromHex(color)
            p.Parent=shell
            return p
        end
        local p=part(shell,"Block",V(1,1,1),C(),"FFF2CD")
        p.Color=Color3.fromHex(color)
        Instance.new("SpecialMesh",p).MeshType=Enum.MeshType.Sphere
        return p
    end
    local body=shape(eggMesh,"FFF2CD")
    local drop=shape(dropMesh,"21C6F6")
    local glint=part(shell,"Ball",V(.105,.105,.105),C(),"FFFFFF",Enum.Material.Neon)
    drop.CastShadow,glint.CastShadow=false,false
    local lines,flakes={},{}
    for i=1,#path-1 do
        local p=part(shell,"Block",V(.06,.06,.2),C(),"512B40")
        p.CastShadow=false
        lines[i]=p
    end
    local debris=model(nil,"Fragmentos")
    for i=1,6 do
        local p=part(debris,"Wedge",V(.15,.24+i%3*.08,.31),C(),"FFE9AB")
        p.CastShadow=false
        flakes[i]=p
    end
    local crack=Instance.new("Sound")
    crack.SoundId="rbxasset://sounds/action_jump_land.mp3"
    crack.PlaybackSpeed=2.4
    crack.Volume=.45
    crack.RollOffMinDistance=8
    crack.RollOffMaxDistance=42
    crack.Parent=flakes[1]
    local landed,ground,origin,start,escaped
    local function animate(a,pos,now,list)
        shell.Parent=root
        if a.ground and not ground then landed=now end
        ground=a.ground
        local danger=false
        for _,other in list do
            if other.i~=a.i and not other.egg and other.safe<=0 and sim.opponents(a,other)
                and (other.x-a.x)^2+(other.z-a.z)^2+(other.y-a.y)^2<81 then
                danger=true
                break
            end
        end
        local age=a.age
        local opening=math.clamp((age-5)*2,0,1)
        local squeeze=if ground and landed then .17*math.max(0,1-(now-landed)*7) else 0
        local stretch=math.min(.13,math.abs(a.vy)*.02)-squeeze+opening*.06*math.sin(now*41)
        local half=V(.86*(1-stretch*.45),1.22*(1+stretch),.86*(1-stretch*.45))
        local wobble=math.sin(now*(if danger then 22 else 9))*(if danger then .12 else .055)
        local tilt=wobble+opening*.17*math.sin(now*38)+(if ground then 0 else .23*math.sin(now*14))
        local eye=workspace.CurrentCamera.CFrame.Position-pos
        local cf=C(pos+V(0,half.Y,0))*R(0,math.atan2(eye.X,eye.Z),0)*R(0,0,tilt)
        body.Size=half*2
        body.CFrame=cf
        body.Transparency=if age<1.5 then .2+.16*math.sin(now*22) else 0
        body.Color=(tints[a.power] or cream):Lerp(gold,opening)
        body.Material=if opening>.55 then Enum.Material.Neon else Enum.Material.SmoothPlastic
        local tremble=math.sin(now*(if danger then 31 else 7))*(if danger then .09 else .035)
        local scale=(if danger then 1.3 else 1)+tremble
        local face=C(cf.Position)*workspace.CurrentCamera.CFrame.Rotation
        drop.CFrame=face*C(.88,.76+tremble-math.clamp(a.vy,-5,5)*.025,.42)*R(0,0,-.36)
        drop.Size=V(.39,.68,.35)*scale
        glint.CFrame=drop.CFrame*C(V(-.08,-.08,.15)*scale)
        drop.Transparency=if age>=5 then 1 else 0
        glint.Transparency=drop.Transparency
        for i,line in lines do
            local t=math.clamp((age-4)*6+1.25-i,0,1)
            line.Transparency=if t>0 then 0 else 1
            if t>0 then
                local p=path[i]*half
                local q=p:Lerp(path[i+1]*half,t)
                line.Size=V(.063,.09,(q-p).Magnitude+.055)
                line.CFrame=cf*CFrame.lookAt((p+q)*.5,q)
            end
        end
    end
    local function release(now,success)
        origin,start,escaped=body.Position,now,success
        ground,landed=nil,nil
        shell.Parent=nil
        debris.Parent=root
        flakes[1].Position=origin
        crack.PlaybackSpeed=if success then 2.4 else 1.55
        crack:Play()
    end
    local function scatter(now)
        if not start then return 1,0 end
        local t=math.min(1,(now-start)/(if escaped then .42 else .26))
        if t>=1 then
            start=nil
            debris.Parent=nil
            return 1,0
        end
        for i,p in flakes do
            local r=if escaped then .55+t*1.45 else (1-t)*.82
            local y=if escaped then (4+i%3)*t-6*t*t else t*.6
            p.CFrame=C(origin)*R(0,i*math.pi/3,0)*C(r,y,0)*R(t*9,i,t*6)
            p.Transparency=t*t
        end
        if not escaped then return 1,0 end
        local grow=math.min(1,t*2)
        return .22+.78*grow*(2-grow)+.09*math.sin(t*math.pi),.45*math.sin(t*math.pi)
    end
    local function swallow(a,pos,elapsed,list,now)
        local u=math.clamp((elapsed-.075)/.32,0,1)
        local rival=list[a.captor]
        local mouth=pos+V(0,2,0)
        if rival and rival.id==a.captorId then
            local toward=V(rival.x,rival.y+1.7,rival.z)-pos
            mouth=pos+toward*math.min(1,5/math.max(.01,toward.Magnitude))
        end
        if u<1 then
            shell.Parent=root
            for _,line in lines do line.Transparency=1 end
            drop.Transparency,glint.Transparency=1,1
            local squeeze=math.sin(math.min(1,u*3)*math.pi)
            local size=math.max(.025,1-u*u)
            body.Size=V(1.72+.6*squeeze,2.44-1.06*squeeze,1.72+.6*squeeze)*size
            local point=(pos+V(0,1.22,0)):Lerp(mouth,u*u)+V(0,1.05*math.sin(u*math.pi),0)
            body.CFrame=C(point)*R(u*4,0,u*5)
            body.Transparency=math.max(0,(u-.8)*5)
        elseif shell.Parent then
            release(now,false)
        end
        scatter(now)
    end
    local function hide()
        shell.Parent,debris.Parent=nil,nil
        start,ground,landed=nil,nil,nil
        crack:Stop()
    end
    return {hide=hide,swallow=swallow,animate=animate,release=release,scatter=scatter,destroy=function()
        shell:Destroy()
        debris:Destroy()
    end}
end
return Shell
