local shared=game:GetService("ReplicatedStorage"):WaitForChild("Eggbound")
local data=require(shared:WaitForChild("RiderData"))
local Sim=require(shared:WaitForChild("Simulation"))
local Scene={}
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
local faded=false
local buildEnvironment=require(script.Parent.Environment)
local Effects=require(script.Parent.Effects)
function Scene.build()
    cliffs=buildEnvironment(root,Sim,part,disc,model,floating,trees)
end
function Scene.sight(eye,focus)
    local delta=eye-focus
    local length2=math.max(.01,delta:Dot(delta))
    for _,tree in trees do
        local offset=tree.center-focus
        local along=math.clamp(offset:Dot(delta)/length2,0,1)
        local hide=(offset-delta*along).Magnitude<5.3
        if tree.hide~=hide then
            for _,p in tree.parts do p.LocalTransparencyModifier=if hide then .96 else 0 end
            tree.hide=hide
        end
    end
    -- Fade the waterfall when looking back through it from the edge.
    local obstructed=math.min(eye.Z,focus.Z)<-38 and math.min(eye.Y,focus.Y)<17
        and math.min(eye.X,focus.X)<16 and math.max(eye.X,focus.X)>-16
    if obstructed~=faded then
        faded=obstructed
        for _,p in cliffs do p.LocalTransparencyModifier=if faded then .93 else 0 end
    end
    for _,pad in floating do
        local t=(pad.center.Y-focus.Y)/(if math.abs(delta.Y)<.01 then .01 else delta.Y)
        local closest=focus+math.clamp(t,0,1)*delta-pad.center
        local hide=math.abs(closest.Y)<2.9 and Vector3.new(closest.X,0,closest.Z).Magnitude<pad.radius+1
        if hide~=pad.hide then
            for _,p in pad.parts do p.LocalTransparencyModifier=if hide then .96 else 0 end
            pad.hide=hide
        end
    end
end

local palettes={
    {["19D9B0"]="FFF6DC",["166491"]="243764",FF5860="FF394C",["324264"]="253566"},
    {["19D9B0"]="FF704D",["166491"]="9B2F51",FF5860="FFCB22"},
    {["19D9B0"]="AC83FF",["166491"]="6230AB",FF5860="4CFEDF"},
    {},
}

function Scene.rider(i,localSlot)
    local hero=i==localSlot
    local bird=model(root,"Jinete "..i)
    local groups={}
    local palette=palettes[1+(i-localSlot)%#palettes]
    for _,row in data do
        local name,shape,hex,x,y,z,w,h,d,angle=table.unpack(row)
        if not groups[name] then groups[name]=model(bird,name) end
        local color=palette[hex] or hex
        if name=="Pilot" and color=="FFF1C7" then color="1D3569" end
        if shape=="Band" then
            disc(groups[name],x,y,z,w/2,h,color)
        else
            part(groups[name],shape,V(w,h,d),CF(x,y,z)*rot(0,0,angle),color)
        end
    end
    for _,group in groups do group.WorldPivot=CFrame.identity end
    local shell=model(root,"Huevo")
    part(shell,"Ball",V(1.68,2.25,1.68),CF(0,1.12,0),"FFF4C9")
    local band=disc(shell,0,1.02,0,.86,.19,"FFA838")
    part(shell,"Ball",V(.24,.47,.2),CF(.52,1.75,-.55)*rot(0,0,.3),"4BDBFF",Enum.Material.Neon)
    shell.WorldPivot=CFrame.identity
    local shadow=disc(root,0,0,0,1.05,.04,"234C43")
    shadow.Transparency=.55
    shadow.CastShadow=false
    local fx=Effects.new(root,part)
    local prevEgg,prevBeat,beatTime=nil,0,-1
    local pos,yaw
    local function update(a,dt,now)
        local target=V(a.x,a.y,a.z)
        local blend=1-math.exp(-dt*32)
        if not pos or (target-pos).Magnitude>9 then pos=target end
        pos=if hero then target else pos:Lerp(target,blend)
        yaw=yaw or a.yaw
        yaw+=math.atan2(math.sin(a.yaw-yaw),math.cos(a.yaw-yaw))*blend
        local base=CF(pos)*rot(0,yaw,0)
        if a.beat~=prevBeat then prevBeat,beatTime=a.beat,now end
        if a.egg~=prevEgg then
            bird.Parent=if a.egg then nil else root
            shell.Parent=if a.egg then root else nil
            prevEgg=a.egg
        end
        local y=Sim.floor(pos.X,pos.Y,pos.Z)
        shadow.Position=V(pos.X,y+.14,pos.Z)
        shadow.Transparency=math.min(.9,.52+(pos.Y-y)*.013)
        fx.update(a,base,now,dt)
        if a.egg then
            band.Color=Effects.colors[a.power] or Effects.colors[3]
            shell:PivotTo(base*rot(0,if hero then math.pi else 0,math.sin(now*14)*math.min(.5,.09+math.abs(a.vy)*.06)))
            for _,p in shell:GetChildren() do
                p.Transparency=if a.age<1.5 then .22+.18*math.sin(now*22) else 0
            end
        else
            local speed=math.sqrt(a.vx^2+a.vz^2)
            local walk=if a.ground then math.min(1,speed/4) else 0
            local stride=math.sin(now*(if speed>8 then 19 else 12))*walk
            local body=base*CF(0,.05*math.abs(stride),0)*rot(if a.dive then -.22 else 0,0,.035*stride)
            groups.Body:PivotTo(body)
            groups.Pilot:PivotTo(body*CF(0,.055*math.sin(now*5),0))
            local flap=if now-beatTime<.24 then math.sin((now-beatTime)*26)*.9 elseif a.dive then -.8 elseif a.ground then -.33 else .12*math.sin(now*4)
            for _,side in {-1,1} do
                local suffix=if side==1 then "R" else "L"
                groups["Wing"..suffix]:PivotTo(body*CF(side*.9,1.38,0)*rot(0,0,side*flap)*CF(-side*.9,-1.38,0))
                groups["Foot"..suffix]:PivotTo(base*CF(0,.29*math.max(0,side*stride),side*.3*stride))
            end
        end
        return pos,yaw
    end
    return {update=update,destroy=function()
        bird:Destroy()
        shell:Destroy()
        shadow:Destroy()
        fx.destroy()
    end}
end
return Scene
