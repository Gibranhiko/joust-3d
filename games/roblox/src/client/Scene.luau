local shared=game:GetService("ReplicatedStorage"):WaitForChild("Eggbound")
local RiderMesh=require(script.Parent:WaitForChild("RiderMesh"))
local Sim=require(shared:WaitForChild("Simulation"))
local Dizzy=require(script.Parent:WaitForChild("Dizzy"))
local Scene={bugs={}}
local V,CF,rot=Vector3.new,CFrame.new,CFrame.Angles
local root=Instance.new("Folder")
root.Name="Isla Corona"
local function part(parent,shape,size,cf,color,material)
    local p=Instance.new("Part")
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.Shape=Enum.PartType[shape]
    p.Size=size
    p.CFrame=cf
    p.Color=Color3.fromHex(color)
    p.Material=material or Enum.Material.SmoothPlastic
    p.Parent=parent
    return p
end
local function disc(parent,x,y,z,r,h,color)
    return part(parent,"Cylinder",V(h,r*2,r*2),CF(x,y,z)*rot(0,0,math.pi/2),color)
end
local function model(parent,name)
    local m=Instance.new("Model")
    m.Name=name
    m.Parent=parent
    return m
end
local floating,trees={},{}
local geometry,cliffs={},{}
local waterfall={parts=cliffs}
local buildEnvironment=require(script.Parent.Environment)
local Shell=require(script.Parent.Shell)
local Effects=require(script.Parent.Effects)
-- Only presentation is culled. Shared collision data remains active everywhere.
local sectors,nearTrees,nearPads={},{},{}
local nextCheck,lastFocus=0,nil
local function indexSectors()
    local function sector(pos)
        local x,z=math.floor(pos.X/32),math.floor(pos.Z/32)
        local key=Sim.cell(pos.X,pos.Z)
        local cell=sectors[key]
        if not cell then
            cell={center=V(x*32+16,0,z*32+16),folder=model(nil,"Sector"),items={},pads={},on=false}
            sectors[key]=cell
        end
        return cell
    end
    -- Group static props once. Never reparent moving actors, lights or the coastline.
    for _,p in root:GetChildren() do
        if p:IsA("BasePart") and math.max(p.Size.X,p.Size.Y,p.Size.Z)<48 then
            p.Parent=sector(p.Position).folder
        end
    end
    for _,pad in floating do
        local cell=sector(pad.center)
        local part=pad.parts[1]
        local group=if #pad.parts==1 then part else part.Parent
        group.Parent=cell.folder
        table.insert(cell.pads,pad)
    end
    for _,tree in trees do
        local cell=sector(tree.center)
        local group=tree.parts[1].Parent
        group.Parent=cell.folder
        table.insert(cell.items,tree)
    end
end
local grass={}
local function refresh(focus)
    local now=os.clock()
    if lastFocus and now<nextCheck and (focus-lastFocus).Magnitude<9 then return end
    lastFocus,nextCheck=focus,now+.2
    table.clear(nearTrees)
    table.clear(nearPads)
    table.clear(grass)
    for _,cell in sectors do
        local d2=(focus.X-cell.center.X)^2+(focus.Z-cell.center.Z)^2
        local on=d2<(if cell.on then 168^2 else 156^2)
        if cell.on~=on then
            cell.on=on
            cell.folder.Parent=if on then root else nil
        end
        if d2<72^2 then
            for _,pad in cell.pads do table.insert(nearPads,pad) end
            for _,tree in cell.items do
                if tree.grass and (tree.center-focus).Magnitude<25 then table.insert(grass,tree) end
                if not tree.small then table.insert(nearTrees,tree) end
            end
        end
    end
end
function Scene.build()
    RiderMesh.prepare()
    Shell.prepare(RiderMesh.build)
    Scene.sync=require(script.Parent.Wildlife)(root,Sim,part,model,Scene.bugs)
    cliffs,geometry,Scene.portals=buildEnvironment(root,Sim,part,disc,model,floating,trees)
    waterfall.parts=cliffs
    Scene.nests=require(script.Parent.Nests)(root,Sim,model,part,disc)
    indexSectors()
    root.Parent=workspace
end
local function fade(group,hide,dt)
    local old=group.alpha or 0
    if hide then group.linger=.045
    elseif (group.linger or 0)>0 then
        group.linger-=dt
        return
    end
    local alpha=if hide then math.min(.97,old+dt*8) else math.max(0,old-dt*6)
    if old==alpha then return end
    group.alpha=alpha
    for _,p in group.parts do p.LocalTransparencyModifier=alpha end
end

-- Test the rendered mesh, not the physics box used by Roblox's MeshPart.
local function meshHit(mesh,from,to)
    local ray=to-from
    local face,hit=mesh:RaycastLocal(from,ray)
    return face~=nil and hit~=nil and (hit-from):Dot(ray)>=0
        and (hit-from).Magnitude<=ray.Magnitude
end
local function blocks(group,eye,body,head)
    local p=group.parts[1]
    local mesh=geometry[p.Name]
    if mesh then
        local cf,scale=p.CFrame,p.MeshSize/p.Size
        local origin=cf:PointToObjectSpace(eye)*scale
        -- From the player outward also catches the entrance when the camera is inside.
        return meshHit(mesh,cf:PointToObjectSpace(body)*scale,origin)
            or meshHit(mesh,cf:PointToObjectSpace(head)*scale,origin)
    end
    if not group.params then
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Include
        local solids={}
        for _,piece in group.parts do
            if piece.Transparency<1 then
                piece.CanQuery=true
                table.insert(solids,piece)
            end
        end
        params.FilterDescendantsInstances=solids
        group.params=params
    end
    -- Start at the rider, so an eye inside a wall still crosses its surface.
    return workspace:Raycast(body,eye-body,group.params)~=nil
        or workspace:Raycast(head,eye-head,group.params)~=nil
end

local nextWind=0
function Scene.sight(eye,pos,egg,dt)
    Scene.portals(pos,os.clock())
    local body=pos+V(0,if egg then .8 else 1.12,0)
    local head=pos+V(0,if egg then 1.85 else 2.95,0)
    local delta=eye-body
    local length2=math.max(.01,delta:Dot(delta))
    refresh(pos)
    local now=os.clock()
    if now>nextWind then
        nextWind=now+.067
        for _,g in grass do
            local p=g.parts[1]
            g.rest=g.rest or p.CFrame
            local bend=math.max(0,1-(g.center-pos).Magnitude/3)
            p.CFrame=g.rest*rot(0,0,.09*math.sin(now*3+g.center.X)+.65*bend)
        end
    end
    for _,tree in nearTrees do
        local offset=tree.center-body
        local along=math.clamp(offset:Dot(delta)/length2,0,1)
        local near=(offset-delta*along).Magnitude<(tree.radius or 5.3)+2
        fade(tree,near and blocks(tree,eye,body,head),dt)
    end
    local falls=math.abs(pos.Z-Sim.fallsZ)<31 and math.abs(pos.X)<39
    fade(waterfall,falls and blocks(waterfall,eye,body,head),dt)
    for _,pad in nearPads do
        local c=pad.center
        local near=(c.X-pos.X)^2+(c.Z-pos.Z)^2<36^2
        -- A platform below both endpoints is a floor, even at the rim.
        local top=c.Y+1.9
        local between=near and math.min(body.Y,eye.Y)<top and math.max(head.Y,eye.Y)>top-4.5
        local hide=between and blocks(pad,eye,body,head)
        fade(pad,hide,dt)
    end
end

local Identity=require(script.Parent:WaitForChild("Identity"))
function Scene.rider(i,localSlot,id)
    local hero=i==localSlot
    local bird=model(root,"Jinete "..i)
    local gold=Instance.new("Highlight")
    gold.DepthMode=Enum.HighlightDepthMode.Occluded
    gold.OutlineColor=Color3.fromRGB(255,210,54)
    gold.FillColor=gold.OutlineColor
    gold.FillTransparency,gold.OutlineTransparency=.83,.05
    gold.Enabled,gold.Parent=false,bird
    local groups=RiderMesh.create(i,bird,model,part)
    local shell=Shell.new(root,model,part,Sim)
    local shadow=disc(root,0,0,0,1.05,.04,"234C43")
    local stars=Dizzy(shadow)
    shadow.Transparency=.55
    shadow.CastShadow=false
    local tag=if hero then nil else Identity.tag(shadow,i,id)
    local fx=Effects.new(root,part,Sim)
    local downward,compression=0,0
    local prevEgg,prevBeat,beatTime=nil,0,-1
    local pos,yaw,escapes
    local scale,sit=1,0
    local level,last,posed=nil,0,false
    local missing=false
    local soaking,heated=false,false
    local lastReward,holdUntil=nil,0
    local function update(a,dt,now,list,observer,targeted,offset,intro)
        if hero and lastReward and lastReward~=a.reward and a.offer>0 then holdUntil=now+.12 end
        lastReward=a.reward
        if now<holdUntil and a.offer>0 and pos and not a.egg and a.defeat==0 then return pos,yaw end
        gold.Enabled=a.primed and not a.egg and a.defeat==0
        local target=V(a.x,a.y,a.z)
        if not hero then
            local d=if targeted then 0 else (target-V(observer.x,observer.y,observer.z)).Magnitude
            local tier=if d<=40 or (level==0 and d<45) then 0
                elseif d<=80 or (level==1 and d<86) then 1
                elseif d<=120 or (level==2 and d<129) then 2 else 3
            if tier~=level then
                if tier>=2 and (not level or level<2) then fx.sleep() end
                if tier==3 then
                    bird.Parent,shadow.Parent=nil,nil
                    shell.hide()
                    prevEgg,pos,yaw=nil,nil,nil
                end
                level,last=tier,0
            end
            if tier==3 then return end
            local interval=if tier==2 then .125 elseif tier==1 then .05 else 0
            if now-last<interval-.001 and prevEgg==a.egg then return end
            if last>0 then dt=math.min(.25,now-last) end
            last=now
            if not shadow.Parent then shadow.Parent=root end
        end
        if (a.wet>0 and not soaking) or (a.heat>0 and not heated) then fx.splash(CF(target),a.heat>0) end
        soaking,heated=a.wet>0,a.heat>0
        if a.defeat>Sim.revealSteps then
            stars(false)
            if not missing then
                fx.sleep()
                bird.Parent=nil
                shadow.Transparency=1
                shell.hide()
                if a.cause~="" then fx.splash(CF(target),a.cause=="lava") end
                if tag then tag(a,target,now) end
                prevEgg,pos,yaw=nil,nil,nil
                missing=true
            end
            if a.cause=="" then shell.swallow(a,target,(Sim.defeatSteps-a.defeat)*Sim.dt+offset,list,now) end
            return target,a.yaw
        end
        if missing then
            missing=false
            shell.hide()
            fx.rebirth(CF(target))
            posed=false
        end
        local revival=if a.defeat>0 then math.clamp((Sim.revealSteps-a.defeat+offset/Sim.dt)/Sim.revealSteps,0,1) else 1
        local blend=1-math.exp(-dt*32)
        if (prevEgg and not a.egg) or not pos or (target-pos).Magnitude>9 then pos=target end
        pos=if hero then target else pos:Lerp(target,blend)
        yaw=yaw or a.yaw
        yaw+=math.atan2(math.sin(a.yaw-yaw),math.cos(a.yaw-yaw))*blend
        local base=CF(pos)*rot(0,yaw+(if hero then intro*2.66 else 0),0)
        if a.beat~=prevBeat then prevBeat,beatTime=a.beat,now end
        if a.egg~=prevEgg then
            bird.Parent=if a.egg then nil else root
            if prevEgg then shell.release(now,a.escaped~=escapes) end
            prevEgg=a.egg
        end
        escapes=a.escaped
        local y=Sim.floor(pos.X,pos.Y,pos.Z)
        shadow.Position=V(pos.X,y+.23,pos.Z)
        local dazed=a.stun>0 and level~=2
        stars(dazed,pos.Y-y+4.25,now)
        if tag then tag(a,pos,now) end
        shadow.Transparency=if a.wet>0 then 1 else math.min(.9,.52+(pos.Y-y)*.013)
        compression*=math.exp(-dt*17)
        if level==0 and not a.egg and a.ground and downward>10 and a.lockout==0 then
            compression=math.min(1,downward/35)
            fx.land(compression)
        end
        downward=if a.egg or a.ground then 0 else -a.vy
        if level~=2 then fx.update(a,base,now,dt,level==1) end
        if a.egg then
            shell.animate(a,pos,now,list)
        else
            local size,lift=shell.scatter(now)
            if revival<1 then
                size=.22+.78*(1-(1-revival)^3)+.08*math.sin(revival*math.pi)
                lift=.66*math.sin(revival*math.pi)
            end
            if scale~=size then
                for _,group in groups do group:ScaleTo(size) end
                scale=size
            end
            if lift>0 then base*=CF(0,lift,0) end
            -- The outer band moves the entire previous pose with one transform.
            if level==2 and posed and size==1 then
                bird:PivotTo(base)
                return
            end
            local speed=math.sqrt(a.vx^2+a.vz^2)
            local walk=if a.ground then math.min(1,speed/4) else 0
            local stride=math.sin(now*(if speed>8 then 19 else 12))*walk
            local flinch=math.clamp(math.max((a.bump-.94)/.26,a.knock/.21),0,1)
            compression=math.max(compression,(a.spring*5)^2)
            sit+=((if a.ground and speed<1 and a.rest>10 then 1 else 0)-sit)*(1-math.exp(-dt*9))
            local body=base*CF(0,-sit*.16-compression*.3,0)*rot(0,0,.38*math.sin(flinch*math.pi*2)*flinch)*CF(0,.05*math.abs(stride),0)*rot(if a.dive then -.56 else 0,0,.035*stride)
            if dazed then
                stride=math.sin(now*32)
                body*=rot(.13*math.sin(now*13),0,.3*math.sin(now*19))
            end
            groups.Body:PivotTo(body)
            groups.Pilot:PivotTo(body*CF(0,.055*math.sin(now*5),0)*(if dazed then rot(0,.4*math.sin(now*21),0) else CFrame.identity))
            local flap=if revival<1 then 1.22*math.sin(revival*math.pi) elseif now-beatTime<.24 then math.sin((now-beatTime)*26)*.9 elseif a.dive then -.8 elseif a.ground then -.33 else .12*math.sin(now*4)
            for _,side in {-1,1} do
                local suffix=if side==1 then "R" else "L"
                groups["Wing"..suffix]:PivotTo(body*CF(side*.9*scale,1.38*scale,0)*rot(0,0,side*flap+(if dazed then .5*math.cos(now*29+side) else 0))*CF(-side*.9*scale,-1.38*scale,0))
                groups["Foot"..suffix]:PivotTo(base*CF(0,.29*math.max(0,side*stride),side*.3*stride-.32*sit))
            end
            if not hero then bird.WorldPivot=base;posed=true end
        end
        return pos,yaw
    end
    return {update=update,destroy=function()
        bird:Destroy()
        shell.destroy()
        shadow:Destroy()
        fx.destroy()
    end}
end
function Scene.pageant(ui,sound)
    return require(script.Parent.Pageant)(root,part,disc,model,ui,sound)
end
return Scene
