-- Build linked Blender meshes once. If the mesh budget is unavailable, keep the original terrain.
local build=require(script.Parent.RiderMesh).build
local data=require(script.Parent.ValleyData)
return function(root,model,trees,floating,sim)
    local pad
    for _,p in sim.pads do
        if p.x==-4 and p.z==99 and p.y==4 and p.r==8 then pad=p;break end
    end
    if not pad then return nil end
    local templates={}
    for name,shape in data do
        local ok,p=pcall(build,shape)
        if not ok then
            for _,item in templates do item:Destroy() end
            warn("Eggbound | Valley fallback",name,p)
            return nil
        end
        templates[name]=p
    end
    local lawn=model(root,"Valle")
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
                local tall=name=="Apple" or name=="Blossom" or name=="Windmill"
                if not tall then p.CastShadow=false end
                table.insert(trees,{center=p.Position,parts={p},small=not tall,radius=if name=="Windmill" then 9 else 5.3})
            end
        end
        template:Destroy()
    end
    return pad
end
