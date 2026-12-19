-- Shared stonework for both courts. The server owns all walkable radii and heights.
local build=require(script.Parent.RiderMesh).build
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local tau=2*math.pi

-- A stepped, fluted drum with an inlaid sun on the cap. One mesh for all the columns.
local function drum()
    local shape={vertices={},faces={},colors={},flat=true,
        palette={"544461","796489","FFF0BD","D69B54","FFC966","AC6154","F6C988","CA9671"}}
    local function tri(a,b,c,color)
        local f=shape.faces
        f[#f+1],f[#f+2],f[#f+3]=a,b,c
        table.insert(shape.colors,color)
    end
    local sides=16
    local prev
    for _,row in {{1,-.5},{1,-.39,1},{.91,-.34,2},{.91,-.29,4},{.82,-.25,3},
        {.82,.19,6},{.88,.23,4},{.88,.29,5},{1,.34,3},{1,.45,2},{.94,.50,3},
        {.76,.50,4},{.68,.50,5},{.32,.50,2},{.23,.50,5}} do
        local base=#shape.vertices/3
        for j=1,sides do
            local t=j*tau/sides
            local v=shape.vertices
            v[#v+1],v[#v+2],v[#v+3]=math.sin(t)*row[1],row[2],math.cos(t)*row[1]
            if prev then
                local k=j%sides+1
                local color=if row[3]==6 then 7+j%2 elseif row[1]==.32 and j%4<2 then 3 else row[3]
                tri(prev+j,prev+k,base+j,color)
                tri(base+j,prev+k,base+k,color)
            end
        end
        prev=base
    end
    for j=2,sides-1 do
        tri(prev+1,prev+j,prev+j+1,3)
        tri(1,j+1,j,1)
    end
    return build(shape)
end

return function(root,sim,model,disc,box,trees,geometry)
    local ok,template,mesh=pcall(drum)
    if ok then geometry.SunColumn=mesh end
    for _,p in sim.rocks do
        local group=model(root,if p.ruin then "Ruinas del viento" else "Coliseo del sol")
        local center=V(p.x,p.y*.5,p.z)
        if ok then
            local pillar=template:Clone()
            pillar.Name="SunColumn"
            pillar.Size=V(p.r*2,p.y,p.r*2)
            pillar.CFrame=C(center)
            pillar.Color=Color3.fromHex(if p.ruin then "BBFFEB" else "FFF0D5")
            pillar.Parent=group
        else
            disc(group,p.x,p.y*.5,p.z,p.r*.86,p.y,"B58672")
            disc(group,p.x,p.y*.92,p.z,p.r,p.y*.16,"FBD184")
            disc(group,p.x,p.y*.09,p.z,p.r,p.y*.18,"5E516E")
        end
        table.insert(trees,{center=center,radius=p.y*.5+p.r,parts=group:GetChildren()})
    end
    if ok then template:Destroy() end
    for _,zone in {sim.duel,sim.arena} do
        local garden=zone==sim.duel
        local x,z,r=zone.x,zone.z,zone.r
        local ink=if garden then "267D79" else "883E52"
        local gold=if garden then "FFF098" else "FFBA58"
        local tile=if garden then "90CF9C" else "E9AB7A"
        local group=model(root,"Mosaico")
        local function inset(radius,y,tint)
            disc(group,x,y,z,radius,.018,tint).CastShadow=false
        end
        inset(r,.068,ink)
        inset(r-1.65,.081,gold)
        inset(r-1.98,.094,tile)
        inset(r*.46,.108,ink)
        inset(r*.44,.121,gold)
        inset(r*.424,.134,ink)
        -- The feather marks point back toward the centre from any approach.
        local function paint(dx,dz,w,d,y,a,color)
            box(group,x+dx,y,z+dz,w,.02,d,color,a).CastShadow=false
        end
        for j=1,32 do
            local t=j*tau/32
            local major=j%4==0
            local radius=if major then r-3.9 else r-.78
            paint(math.sin(t)*radius,math.cos(t)*radius,if major then 1.6 else .29,
                if major then 1.6 else 1.1,.123,t+(if major then math.pi/4 else 0),if major then ink else gold)
        end
        for side=-1,1,2 do
            for j=0,2 do
                paint(side*(5.5-j*.63),-2.1+j*2.1,6-j*1.35,1.35,.153,side*.28,if j==1 then gold else "FFF0BC")
            end
        end
        paint(0,0,3.7,3.7,.155,math.pi/4,gold)
        paint(0,0,2,2,.18,math.pi/4,"FFF4D4")
        table.insert(trees,{center=V(x,0,z),small=true,parts=group:GetChildren()})
    end
end
