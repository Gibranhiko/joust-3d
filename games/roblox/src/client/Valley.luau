-- Build linked Blender meshes once. If the mesh budget is unavailable, keep the original terrain.
local build=require(script.Parent.RiderMesh).build
local data=require(script.Parent.ValleyData)
return function(root,model,trees,floating,sim)
    local pad
    for _,p in sim.pads do
        if p.x==-4 and p.z==99 and p.y==4 and p.r==8 then pad=p;break end
    end
    if not pad then return nil end
    local templates,geometry={},{}
    for name,shape in data do
        local ok,p,mesh=pcall(build,shape)
        if not ok then
            for _,item in templates do item:Destroy() end
            warn("Eggbound | Valley fallback",name,p)
            return nil
        end
        templates[name],geometry[name]=p,mesh
    end
    local lawn=model(root,"Valle")
    local plants={}
    for name,shape in data do
        local template=templates[name]
        for _,row in shape.placements do
            local p=template:Clone()
            p.Name=name
            p.Color=Color3.new(1,1,1)
            p.Size=template.Size*Vector3.new(row[13],row[14],row[15])
            p.CFrame=CFrame.new(table.unpack(row,1,12))
            if name=="GardenPad" then
                p.Parent=lawn
                table.insert(floating,{center=Vector3.new(pad.x,pad.y-1.9,pad.z),radius=pad.r,parts={p}})
            elseif name=="Trail" then
                p.CastShadow=false
                p.Parent=lawn
            else
                local group=model(lawn,name)
                p.Parent=group
                plants[name]=plants[name] or p
                local tall=name=="Apple" or name=="Blossom" or name=="Windmill"
                if not tall then p.CastShadow=false end
                table.insert(trees,{center=p.Position,parts={p},small=not tall,radius=if name=="Windmill" then 9 else 5.3})
            end
        end
        template:Destroy()
    end
    -- Reuse the Blender kit without duplicating mesh data. Preserve the walkable height.
    local tile=lawn:FindFirstChild("GardenPad")
    local palette={"FFFFFF","FFE7CA","D6FFEF","FFE1E8"}
    for i,padInfo in sim.pads do
        if padInfo==pad then continue end
        local size=padInfo.r/pad.r
        local island=tile:Clone()
        island.Size=tile.Size*Vector3.new(size,1,size)
        island.Color=Color3.fromHex(palette[(i-1)%4+1])
        island.CFrame=CFrame.new(padInfo.x,padInfo.y,padInfo.z)
            *CFrame.Angles(0,i*2.4,0)*CFrame.new(.0664*size,-1.5108,-.0473*size)
        island.Parent=lawn
        table.insert(floating,{center=Vector3.new(padInfo.x,padInfo.y-1.9,padInfo.z),
            radius=padInfo.r,parts={island}})
    end
    local function plant(name,x,z,k,angle,small)
        local group=model(lawn,name)
        local source=plants[name]
        local item=source:Clone()
        local row=data[name].placements[1]
        item.Size=source.Size*(k/row[13])
        item.CFrame=CFrame.new(x,k*row[2]/row[14],z)*CFrame.Angles(0,angle,0)
        item.Parent=group
        table.insert(trees,{center=item.Position,parts={item},small=small,radius=k*5.3})
    end
    for i=1,16 do
        local t=i*math.pi/8
        plant("Blossom",-71+math.sin(t)*27,-5+math.cos(t)*27,.74+.1*(i%4),t,false)
    end
    for i=1,30 do
        local t=i*math.pi/15
        local x,z=math.sin(t)*124,math.cos(t)*124
        if math.abs(x)>=18 and not (z>95 and math.abs(x)<42) then
            plant(if i%3==0 then "Blossom" else "Apple",x,z,.8+.09*(i%4),t,false)
        end
    end
    for i=-9,21 do
        local z=34-i*5.4
        local side=if i%2==0 then 1 else -1
        if math.abs(z)>9 then
            plant("Grasses",math.sin(z*.14)*4+side*4.2,z,.72+.1*(i%3),i,true)
        end
    end
    for _,x in {-23,23} do
        plant("Apple",x,148,.86,x,false)
        plant("Hedge",x,144,1.2,x,true)
    end
    return pad,geometry
end
