-- Build the Blender geometry once, before the render callback is bound.
local assets=game:GetService("AssetService")
local data=require(game:GetService("ReplicatedStorage"):WaitForChild("Eggbound"):WaitForChild("RiderData"))
local templates={}
local RiderMesh={}
local alba={["19D9B0"]="FFF6DC",["166491"]="243764",FF5860="FF394C",["324264"]="253566"}

function RiderMesh.build(shape)
    local mesh=assert(assets:CreateEditableMesh(),"mesh budget exhausted")
    local ids={}
    local v=shape.vertices
    for i=1,#v,3 do
        table.insert(ids,mesh:AddVertex(Vector3.new(v[i],v[i+1],v[i+2])))
    end
    local palette={}
    if shape.palette then
        for i,hex in shape.palette do palette[i]=mesh:AddColor(Color3.fromHex(hex),1) end
    end
    local f=shape.faces
    for i=1,#f,3 do
        local face=mesh:AddTriangle(ids[f[i]],ids[f[i+1]],ids[f[i+2]])
        if shape.colors then
            local color=palette[shape.colors[(i+2)//3]]
            mesh:SetFaceColors(face,{color,color,color})
        end
        if shape.flat then
            local n=mesh:AddNormal()
            mesh:SetFaceNormals(face,{n,n,n})
        end
    end
    mesh:RemoveUnused()
    local fixed=assets:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true})
    mesh:Destroy()
    assert(fixed,"fixed mesh budget exhausted")
    local p=assets:CreateMeshPartAsync(Content.fromObject(fixed),{
        CollisionFidelity=Enum.CollisionFidelity.Box,
    })
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.Material=Enum.Material.SmoothPlastic
    return p,fixed
end

function RiderMesh.prepare()
    if not game:IsLoaded() then game.Loaded:Wait() end
    for i,shape in data.shapes do
        local ok,p=pcall(RiderMesh.build,shape)
        if not ok then
            for _,template in templates do template:Destroy() end
            table.clear(templates)
            warn("Eggbound | Using basic rider shapes",i,p)
            return
        end
        templates[i]=p
    end
    if game:GetService("RunService"):IsStudio() then
        print("Eggbound | Blender templates",#templates)
    end
end

function RiderMesh.create(index,bird,model,part)
    local groups={}
    local rows=({data.Brisa,data.Brasa,data.Chispa,data.Brisa})[index]
    for _,row in rows do
        local name,id,hex,w,h,d=table.unpack(row,1,6)
        local cf=CFrame.new(table.unpack(row,7))
        if not groups[name] then groups[name]=model(bird,name) end
        local parent=groups[name]
        if index==1 then hex=alba[hex] or hex end
        local size=Vector3.new(w,h,d)
        if templates[id] then
            local p=templates[id]:Clone()
            p.Size=size
            p.CFrame=cf
            p.Color=Color3.fromHex(hex)
            p.Parent=parent
        elseif data.shapes[id].kind=="Band" then
            part(parent,"Cylinder",Vector3.new(h,w,d),cf*CFrame.Angles(0,0,math.pi/2),hex)
        else
            part(parent,data.shapes[id].kind,size,cf,hex)
        end
    end
    for _,group in groups do group.WorldPivot=CFrame.identity end
    return groups
end
return RiderMesh
