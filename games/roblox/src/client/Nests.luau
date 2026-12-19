-- One persistent model per occupied human slot. Only the added layer animates.
local Players=game:GetService("Players")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local Identity=require(script.Parent.Identity)
return function(root,sim,model,part,disc)
    local slots={}
    local function create(a)
        local n=sim.sites[a.site]
        local home=model(root,"Nido "..a.i)
        local color=Identity.colors[a.i]
        local function box(parent,x,y,z,w,h,d,tint,angle,roll)
            return part(parent,"Block",V(w,h,d),C(n.x+x,y,n.z+z)*R(0,angle or 0,roll or 0),tint)
        end
        local function oval(parent,x,y,z,w,h,d,tint,angle)
            local p=part(parent,"Ball",Vector3.one,C(n.x+x,y,n.z+z)*R(0,angle or 0,0),tint)
            local mesh=Instance.new("SpecialMesh")
            mesh.MeshType=Enum.MeshType.Sphere
            mesh.Scale=V(w,h,d)
            mesh.Parent=p
        end
        disc(home,n.x,.05,n.z,3.15,.12,"76C153")
        disc(home,n.x,.14,n.z,2.58,.17,"D5904E")
        disc(home,n.x,.23,n.z,2.17,.11,"FFE08D")
        for i=1,16 do
            local t=i*math.pi/8
            local x,z=math.sin(t),math.cos(t)
            box(home,2.53*x,.37,2.53*z,1.42,.34,.53,if i%2==0 then "9C522C" else "C3763F",t,.13)
            box(home,2.47*x,.56,2.47*z,1.26,.19,.28,if i%2==0 then "F6B94D" else "EF9941",t,-.18)
            if i%3==0 then oval(home,2.84*x,.55,2.84*z,.55,.26,1.14,"7DB536",t+.6) end
        end
        box(home,-2.78,1.05,0,.22,2.1,.22,"803D2A")
        box(home,-2.78,1.84,0,1.15,.92,.23,color,0,-.08)
        box(home,-2.78,1.84,.14,.46,.46,.08,"FFF3C0",0,.785)
        local anchor=box(home,-2.78,3.1,0,.1,.1,.1,color)
        anchor.Transparency=1
        local tag=Instance.new("BillboardGui")
        tag.Size=UDim2.fromOffset(180,22)
        tag.MaxDistance=33
        tag.Parent=anchor
        local label=Instance.new("TextLabel")
        label.Size=UDim2.fromScale(1,1)
        label.BackgroundColor3=Color3.fromHex("192C49")
        label.BackgroundTransparency=.14
        label.TextColor3=Color3.fromHex("FFF4CD")
        label.Font=Enum.Font.GothamBold
        label.Text=""
        label.Visible=false
        label.TextSize=12
        label.TextTruncate=Enum.TextTruncate.AtEnd
        label.Parent=tag
        Instance.new("UICorner",label).CornerRadius=UDim.new(.5,0)
        local glow=Instance.new("ParticleEmitter")
        glow.Texture="rbxasset://textures/particles/sparkles_main.dds"
        glow.Color=ColorSequence.new(Color3.fromHex("FFCE42"),Color3.new(1,1,1))
        glow.Rate=6
        glow.Lifetime=NumberRange.new(.45,.85)
        glow.Speed=NumberRange.new(1,3)
        glow.SpreadAngle=Vector2.new(65,65)
        glow.Enabled=false
        glow.Parent=anchor
        local function add(level)
            local layer=model(home,"Nivel "..level)
            if level==2 then
                oval(layer,0,.24,0,4.5,.33,4.5,color)
                for j=0,6 do
                    local t=math.pi*j/3.5
                    local x,z=2.55*math.sin(t),2.55*math.cos(t)
                    for k=1,5 do
                        local b=k*math.pi*.4
                        oval(layer,x+.22*math.cos(b),.75,z+.22*math.sin(b),.33,.26,.33,
                            if j%2==0 then "FF88AD" else "FFF7DF")
                    end
                    oval(layer,x,.86,z,.32,.27,.32,"FFBF20")
                end
            else
                -- Keep the middle free for takeoff, even with the roof and pennant.
                local x=3.05
                box(layer,x,1.45,-1.25,2.2,2.9,2.35,"FFD083")
                for side=-1,1,2 do
                    box(layer,x+side*.98,1.54,-.02,.21,2.92,.22,"995237")
                    box(layer,x+side*.67,3.21,-1.25,1.88,.34,3.13,color,0,-side*.63)
                    box(layer,x+side*.67,3.15,.31,1.92,.2,.18,"FFF2CC",0,-side*.63)
                end
                box(layer,x,2.94,-.04,1.8,.84,.15,"FABA60")
                oval(layer,x,1.82,.02,1.12,1.25,.24,"55354B")
                box(layer,x,1.12,.17,1.55,.18,.64,"B06334")
                box(layer,x,4.52,-1.55,.12,1.68,.12,"744132")
                box(layer,x+.55,5,-1.55,1.12,.63,.1,color,0,-.12)
                box(layer,x+.55,5,-1.47,.28,.28,.08,"FFF9B9",0,.785)
            end
            return layer
        end
        local ornament
        local function decorate(id)
            if ornament then ornament:Destroy();ornament=nil end
            if id==0 then return end
            ornament=model(home,"Adorno")
            local x,z=-2.25,1.85
            box(ornament,x,1.05,z,.13,1.95,.13,if id==1 then "429457" else "884831")
            if id==1 then
                for j=1,8 do
                    local t=j*math.pi/4
                    oval(ornament,x+.47*math.cos(t),2.15+.47*math.sin(t),z,.56,.56,.21,"FFCF35")
                end
                oval(ornament,x,2.15,z+.13,.69,.69,.27,"954126")
                oval(ornament,x+.3,1.22,z,.72,.28,.35,"6EC748")
            elseif id==2 then
                box(ornament,x,2.21,z,.85,1.08,.85,"FFAB45").Material=Enum.Material.Neon
                for side=-1,1,2 do
                    box(ornament,x,2.21+side*.59,z,1.09,.16,1.09,"B33243")
                    box(ornament,x+side*.42,2.21,z+.42,.09,1.12,.09,"852942")
                end
                oval(ornament,x,2.96,z,.31,.31,.31,"FFE183")
            elseif id==3 then
                for j=1,5 do
                    local t=j*math.pi*.4
                    box(ornament,x+.34*math.sin(t),2.32+.34*math.cos(t),z,.48,.48,.27,"72EFFF",0,.785-t).Material=Enum.Material.Neon
                end
                oval(ornament,x,2.32,z+.18,.56,.56,.3,"FFF4C9")
            elseif id==4 then
                oval(ornament,x,2.16,z,1.25,1.49,1.04,"FFC437")
                for side=-1,1,2 do
                    oval(ornament,x+side*.22,2.25,z+.5,.12,.18,.09,"472533")
                    oval(ornament,x+side*.14,2.05,z+.54,.35,.13,.1,"613327")
                end
                box(ornament,x,2.82,z,.82,.18,.58,"ED7620")
                for j=-1,1 do
                    box(ornament,x+j*.32,2.98,z,.18,.38,.39,"FFF277",0,-j*.33)
                end
            end
        end
        local function relocate(site)
            home:PivotTo(home:GetPivot()+V(site.x-n.x,0,site.z-n.z))
            n=site
        end
        return {id=a.id,home=home,level=1,add=add,tag=label,glow=glow,site=a.site,relocate=relocate,decorate=decorate}
    end
    return function(list,viewer,title,preview)
        local now=os.clock()
        for i,a in list do
            local s=slots[i]
            if s and s.id~=a.id then
                s.home:Destroy()
                slots[i],s=nil,nil
            end
            if a.id==0 then continue end
            local first=not s
            if not s then s=create(a); slots[i]=s end
            local choice=if a==viewer and preview then preview else a
            local n=sim.sites[choice.site]
            if s.site~=choice.site then s.relocate(n);s.site=choice.site end
            if s.decor~=choice.decor then s.decorate(choice.decor);s.decor=choice.decor end
            local from=preview and sim.sites[preview.site] or viewer
            local close=(from.x-n.x)^2+(from.z-n.z)^2<85^2
            if close~=s.close then
                s.home.Parent=if close then root else nil
                s.close=close
            end
            if viewer~=a and not s.named then
                local owner=Players:GetPlayerByUserId(a.id)
                if owner then
                    s.tag.Text=Identity.marks[i].."  Nido de "..owner.DisplayName
                    s.tag.Visible=true
                    s.named=true
                end
            end
            if viewer==a and close and (s.score~=a.history+a.points or s.stage~=a.nest) then
                s.score,s.stage=a.history+a.points,a.nest
                local goal=sim.threshold[a.nest]
                s.tag.Text=Identity.marks[i].."  "..(if not goal then "Mi casita"
                    elseif sim.unlocked(a) then "¡Mejora disponible!"
                    else "Mi nido  ·  "..s.score.."/"..goal)
                s.tag.Visible=true
            end
            if not s.crystal and bit32.band(a.discovered,8)~=0 then
                local base=C(n.x+2.85,0,n.z+1.45)
                disc(s.home,n.x+2.85,.42,n.z+1.45,.48,.72,"9D5933")
                disc(s.home,n.x+2.85,.81,n.z+1.45,.55,.12,"FFE299")
                s.crystal=part(s.home,"Block",V(.63,.63,.63),base*C(0,1.4,0)*R(.615,0,.785),"FFB522")
                part(s.home,"Block",V(.16,.16,.05),base*C(-.08,1.53,.39)*R(0,0,.785),"FFF5CE",Enum.Material.Neon)
            end
            s.tag.Parent.Enabled=not title
            s.glow.Enabled=not title and close and viewer==a and sim.unlocked(a)
            while s.level<a.nest do
                s.level+=1
                local layer=s.add(s.level)
                if not first and close then
                    s.layer,s.start=layer,now
                    s.glow:Emit(24)
                end
            end
            if s.layer then
                local u=math.min(1,(now-s.start)/.55)
                s.layer:ScaleTo(.12+.88*(1-(1-u)^3)+.1*math.sin(u*math.pi))
                if u==1 then s.layer=nil end
            end
        end
    end
end
