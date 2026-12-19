-- Cut only the visual skins. The authoritative circles stay in Routes.
local build=require(script.Parent.RiderMesh).build
local V=Vector3.new
return function(map,cache)
    return function(parent,x,y,z,w,d,color,round)
        local halfX,halfZ=w/2,d/2
        local holes={}
        local cuts={-halfZ,halfZ}
        local steps=if round then 96 else 1
        for i=1,steps-1 do table.insert(cuts,halfZ*math.cos(i*math.pi/steps)) end
        for _,p in map.pools do
            local dx,dz=p.x-x,p.z-z
            if p.kind=="water" and math.abs(dx)+p.r<=halfX and math.abs(dz)+p.r<=halfZ then
                table.insert(holes,{x=dx,z=dz,r=p.r})
                for i=0,24 do table.insert(cuts,dz+p.r*math.cos(i*math.pi/24)) end
            end
        end
        table.sort(cuts)
        table.sort(holes,function(a,b) return a.x<b.x end)
        local shape={vertices={},faces={},colors={},palette={color,"498989","826556"},flat=true}
        local v,f=shape.vertices,shape.faces
        local function quad(a,b,c,e,tint)
            local n=#v/3
            for _,p in {a,b,c,e} do
                table.insert(v,p.X)
                table.insert(v,p.Y+2.5)
                table.insert(v,p.Z)
            end
            if (b-a):Cross(c-a).Magnitude>1e-6 then
                table.insert(f,n+1);table.insert(f,n+2);table.insert(f,n+3)
                table.insert(shape.colors,tint)
            end
            if (c-a):Cross(e-a).Magnitude>1e-6 then
                table.insert(f,n+1);table.insert(f,n+3);table.insert(f,n+4)
                table.insert(shape.colors,tint)
            end
        end
        local function width(r,s)
            return math.sqrt(math.max(0,r*r-s*s))
        end
        local down=V(0,5,0)
        for i=2,#cuts do
            local a,b=cuts[i-1],cuts[i]
            if b-a<.00001 then continue end
            local l=if round then width(halfX,a) else halfX
            local r=if round then width(halfX,b) else halfX
            local left,right=V(-l,0,a),V(-r,0,b)
            if round then
                quad(left,left-down,right-down,right,3)
                quad(-left,-left-down,-right-down,-right,3)
            end
            for _,p in holes do
                if math.abs((a+b)/2-p.z)>=p.r then continue end
                local da,db=width(p.r,a-p.z),width(p.r,b-p.z)
                local u,t=V(p.x-da,0,a),V(p.x-db,0,b)
                quad(left,right,t,u,1)
                left,right=V(p.x+da,0,a),V(p.x+db,0,b)
                quad(u,t,t-down,u-down,2)
                quad(right,left,left-down,right-down,2)
            end
            quad(left,right,V(r,0,b),V(l,0,a),1)
        end
        local ok,skin,mesh=pcall(build,shape)
        if not ok then
            warn("Eggbound | Shore fallback",skin)
            for _,p in holes do
                local pool=Instance.new("Part")
                pool.Name="Poza"
                pool.Shape=Enum.PartType.Cylinder
                pool.Anchored=true
                pool.CanCollide,pool.CanTouch,pool.CanQuery,pool.CastShadow=false,false,false,false
                pool.Size=V(.05,2*p.r,2*p.r)
                pool.CFrame=CFrame.new(x+p.x,y+.18,z+p.z)*CFrame.Angles(0,0,math.pi/2)
                pool.Color=Color3.fromHex("228FC2")
                pool.Parent=parent
            end
            return false
        end
        table.insert(cache,mesh)
        skin.Name="Orilla"
        skin.Color=Color3.new(1,1,1)
        skin.DoubleSided=true
        skin.CastShadow=false
        skin.Position=V(x,y-2.5,z)
        skin.Parent=parent
        return true
    end
end
