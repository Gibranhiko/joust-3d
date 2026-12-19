-- One local terrain pass on the 4-stud grid. Never clear or rewrite on camera movement.
local shared=game:GetService("ReplicatedStorage"):WaitForChild("Eggbound")
local Meadow=require(shared.Meadow)
local royal=require(shared.Coronation)
local V=Vector3.new
local terrain=workspace.Terrain
local grass,water,air=Enum.Material.Grass,Enum.Material.Water,Enum.Material.Air

local function exclusions(sim,trails)
    local blocked={}
    local function clear(x,z,r)
        for i=math.floor((x-r)/4),math.floor((x+r)/4) do
            for j=math.floor((z-r)/4),math.floor((z+r)/4) do
                if (4*i+2-x)^2+(4*j+2-z)^2<=r*r then blocked[i*1024+j]=true end
            end
        end
    end
    for _,p in {sim.portal,sim.returnGate,sim.routes.gate,sim.duel,sim.arena} do clear(p.x,p.z,p.r+7) end
    for _,p in sim.sites do clear(p.x,p.z,10) end
    for _,p in sim.pads do clear(p.x,p.z,p.r+4) end
    for _,p in sim.rocks do clear(p.x,p.z,p.r+3) end
    for _,p in Meadow.new(sim).items do
        if p.y<4 then clear(p.x,p.z,if p.kind=="bug" then 8 else 5) end
    end
    clear(royal.x,royal.z,13)
    for _,p in royal.stones do clear(p.x,p.z,7) end
    clear(0,sim.fallsZ,22)
    for z=141,202,4 do clear(0,z,7) end
    for _,line in trails do
        local ax,az,bx,bz,w=table.unpack(line)
        local steps=math.max(1,math.ceil(math.sqrt((ax-bx)^2+(az-bz)^2)/3))
        for i=0,steps do
            clear(ax+(bx-ax)*i/steps,az+(bz-az)*i/steps,w*.5+3.8)
        end
    end
    return blocked
end

local function meadow(sim,blocked,cx,radius,margin)
    local map=sim.routes
    local x0,z0=math.floor((cx-radius)/4),math.floor(-radius/4)
    local n=math.ceil(radius/2)+1
    local materials,fill={},{}
    local planted,area=0,0
    for i=1,n do
        local ix=x0+i-1
        local x=ix*4+2
        local m,o={{},{}},{{},{}}
        materials[i],fill[i]=m,o
        for j=1,n do
            local iz=z0+j-1
            local z=iz*4+2
            local kind,density=air,0
            if (x-cx)^2+z*z<=(radius-margin)^2 then
                area+=1
                if map.risk(x,z,3)=="water" then
                    kind,density=water,1
                elseif not blocked[ix*1024+iz] and not map.cave(x,0,z)
                    and map.risk(x,z,6)=="" and map.height(x,z)==0 then
                    local noise=math.noise(x/34,z/34,1.42)+.4*math.noise(x/13,z/13,2.34)
                    if noise>(if sim.garden(x,z) then -.16 elseif cx==0 then .09 else -.09) then
                        kind,density=grass,.50+math.min(.08,noise*.12)
                        planted+=1
                    end
                end
            end
            m[1][j],m[2][j]=kind,kind
            o[1][j],o[2][j]=if density>0 then 1 else 0,density
        end
        if i%32==0 then task.wait() end
    end
    local lo=V(x0*4,-8,z0*4)
    terrain:WriteVoxels(Region3.new(lo,lo+V(n*4,8,n*4)),4,materials,fill)
    if game:GetService("RunService"):IsStudio() then print("Eggbound | meadow",cx,planted,area) end
end

return function(sim,trails)
    local map=sim.routes
    terrain:SetMaterialColor(grass,Color3.fromHex("78C961"))
    workspace.GlobalWind=V(5,0,1.8)
    terrain.WaterColor=Color3.fromHex("29B8CB")
    terrain.WaterTransparency=.45
    terrain.WaterReflectance=.24
    terrain.WaterWaveSize=.12
    terrain.WaterWaveSpeed=9
    -- Two cells of water above the seabed, including the flight corridor.
    local span=math.ceil((map.limit+48)/4)*4
    terrain:FillBlock(CFrame.new(0,map.sea-4,0),V(span*2,8,span*2),water)
    local blocked=exclusions(sim,trails)
    meadow(sim,blocked,0,map.coast,6)
    meadow(sim,blocked,map.island.x,map.island.r,18)
end
