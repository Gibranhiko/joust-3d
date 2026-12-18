local shared=game:GetService("ReplicatedStorage"):WaitForChild("Eggbound")
local RiderMesh=require(script.Parent:WaitForChild("RiderMesh"))
local Sim=require(shared:WaitForChild("Simulation"))
local Scene={bugs={}}
local V,CF,rot=Vector3.new,CFrame.new,CFrame.Angles
local root=Instance.new("Folder")
root.Name="Isla Corona"
root.Parent=workspace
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
local cliffs={}
local waterfall={parts=cliffs}
local buildEnvironment=require(script.Parent.Environment)
local Shell=require(script.Parent.Shell)
local Effects=require(script.Parent.Effects)
-- Batch decorative models by cell. Platforms always remain available to the camera.
local sectors,nearTrees={},{}
local nextCheck,lastFocus=0,nil
local function indexTrees()
    for _,tree in trees do
        local x,z=math.floor(tree.center.X/32),math.floor(tree.center.Z/32)
        local key=x*100+z
        local cell=sectors[key]
        if not cell then
            cell={center=V(x*32+16,0,z*32+16),folder=model(root,"Vegetación"),items={}}
            sectors[key]=cell
        end
        local group=tree.parts[1].Parent
        group.Parent=cell.folder
        table.insert(cell.items,tree)
    end
end
local function refresh(focus)
    local now=os.clock()
    if lastFocus and now<nextCheck and (focus-lastFocus).Magnitude<9 then return end
    lastFocus,nextCheck=focus,now+.2
    table.clear(nearTrees)
    for _,cell in sectors do
        local d2=(focus.X-cell.center.X)^2+(focus.Z-cell.center.Z)^2
        local on=d2<(if cell.on then 168^2 else 156^2)
        if cell.on~=on then
            cell.on=on
            cell.folder.Parent=if on then root else nil
        end
        if d2<64^2 then
            for _,tree in cell.items do
                if not tree.small then table.insert(nearTrees,tree) end
            end
        end
    end
end
function Scene.build()
    RiderMesh.prepare()
    Shell.prepare(RiderMesh.build)
    Scene.sync=require(script.Parent.Wildlife)(root,Sim,part,model,Scene.bugs)
    cliffs,Scene.portals=buildEnvironment(root,Sim,part,disc,model,floating,trees)
    waterfall.parts=cliffs
    Scene.nests=require(script.Parent.Nests)(root,Sim,model,part,disc)
    indexTrees()
end
local function fade(group,hide,dt)
    local old=group.alpha or 0
    local alpha=if hide then math.min(.97,old+dt*10) else math.max(0,old-dt*6)
    if old==alpha then return end
    group.alpha=alpha
    for _,p in group.parts do p.LocalTransparencyModifier=alpha end
end

local function intersects(eye,target,pad)
    local c=pad.center
    return Sim.crosses(eye.X,eye.Y,eye.Z,target.X,target.Y,target.Z,
        c.X,c.Y+2,c.Z,pad.radius+.85,4.9)
end

function Scene.sight(eye,focus,pos,aim,dt)
    Scene.portals(pos,os.clock())
    local delta=eye-focus
    local length2=math.max(.01,delta:Dot(delta))
    refresh(focus)
    for _,tree in nearTrees do
        local offset=tree.center-focus
        if (tree.alpha or 0)==0 and offset:Dot(offset)>34^2 then continue end
        local along=math.clamp(offset:Dot(delta)/length2,0,1)
        fade(tree,(offset-delta*along).Magnitude<(tree.radius or 5.3),dt)
    end
    fade(waterfall,Sim.crosses(eye.X,eye.Y,eye.Z,focus.X,focus.Y,focus.Z,0,17,-106,16.5,17),dt)
    local feet,head=pos+V(0,.25,0),pos+V(0,3.45,0)
    for _,pad in floating do
        local c=pad.center
        local hide=false
        if (c.X-pos.X)^2+(c.Z-pos.Z)^2<42^2 then
            hide=intersects(eye,feet,pad) or intersects(eye,head,pad)
                or (aim~=nil and intersects(eye,aim,pad))
        end
        fade(pad,hide,dt)
    end
end

function Scene.rider(i,localSlot)
    local hero=i==localSlot
    local bird=model(root,"Jinete "..i)
    local gold=Instance.new("Highlight")
    gold.DepthMode=Enum.HighlightDepthMode.Occluded
    gold.OutlineColor=Color3.fromRGB(255,210,54)
    gold.FillColor=gold.OutlineColor
    gold.FillTransparency,gold.OutlineTransparency=.83,.05
    gold.Enabled,gold.Parent=false,bird
    local groups=RiderMesh.create(1+(i-localSlot)%4,bird,model,part)
    local shell=Shell.new(root,model,part,Sim)
    local shadow=disc(root,0,0,0,1.05,.04,"234C43")
    shadow.Transparency=.55
    shadow.CastShadow=false
    local fx=Effects.new(root,part)
    local prevEgg,prevBeat,beatTime=nil,0,-1
    local pos,yaw,escapes
    local scale,sit=1,0
    local level,last,posed=nil,0,false
    local function update(a,dt,now,list,observer,targeted)
        gold.Enabled=a.primed and not a.egg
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
        local blend=1-math.exp(-dt*32)
        if (prevEgg and not a.egg) or not pos or (target-pos).Magnitude>9 then pos=target end
        pos=if hero then target else pos:Lerp(target,blend)
        yaw=yaw or a.yaw
        yaw+=math.atan2(math.sin(a.yaw-yaw),math.cos(a.yaw-yaw))*blend
        local base=CF(pos)*rot(0,yaw,0)
        if a.beat~=prevBeat then prevBeat,beatTime=a.beat,now end
        if a.egg~=prevEgg then
            bird.Parent=if a.egg then nil else root
            if prevEgg then shell.release(now,a.escaped~=escapes) end
            prevEgg=a.egg
        end
        escapes=a.escaped
        local y=Sim.floor(pos.X,pos.Y,pos.Z)
        shadow.Position=V(pos.X,y+.14,pos.Z)
        shadow.Transparency=math.min(.9,.52+(pos.Y-y)*.013)
        if level~=2 then fx.update(a,base,now,dt,level==1) end
        if a.egg then
            shell.animate(a,pos,now,list)
        else
            local size,lift=shell.scatter(now)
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
            local flinch=math.clamp((a.bump-.94)/.26,0,1)
            sit+=((if a.ground and speed<1 and a.rest>10 then 1 else 0)-sit)*(1-math.exp(-dt*9))
            local body=base*CF(0,-sit*.16,0)*rot(0,0,.38*math.sin(flinch*math.pi*2)*flinch)*CF(0,.05*math.abs(stride),0)*rot(if a.dive then -.22 else 0,0,.035*stride)
            groups.Body:PivotTo(body)
            groups.Pilot:PivotTo(body*CF(0,.055*math.sin(now*5),0))
            local flap=if now-beatTime<.24 then math.sin((now-beatTime)*26)*.9 elseif a.dive then -.8 elseif a.ground then -.33 else .12*math.sin(now*4)
            for _,side in {-1,1} do
                local suffix=if side==1 then "R" else "L"
                groups["Wing"..suffix]:PivotTo(body*CF(side*.9*scale,1.38*scale,0)*rot(0,0,side*flap)*CF(-side*.9*scale,-1.38*scale,0))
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
return Scene
