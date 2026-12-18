-- Session-only hints. Read snapshots, never pause the simulation or gate a route.
return function(sim,bugs,lock)
    local learned,shown={},{}
    local zone,arrival,untilTime=nil,nil,0
    local function tip(id,text,now)
        if learned[id] then return nil end
        if not shown[id] or now-shown[id]>22 then shown[id]=now end
        if now-shown[id]<6 then return text end
        return nil
    end
    return function(a,pad,busy,looked)
        local now=os.clock()
        local current=sim.zone(a.x,a.z)
        if current~=zone then
            zone=current
            arrival=if not zone then "Exploración  ·  Zona segura"
                elseif zone==sim.duel then "Duelo  ·  Pisa al rival y atrapa el huevo"
                else "Arena  ·  Combate libre"
            untilTime=now+2
        end
        local speed=a.vx*a.vx+a.vz*a.vz
        if speed>2 then learned.move=true end
        if a.ground and speed>64 then learned.run=true end
        if a.beat>0 then learned.flap=true end
        if lock.point then learned.lock=true end
        if a.dive and not a.meteor then learned.dive=true end
        if a.casts>0 then learned.power=true end
        if a.charge>=1 or a.strong then learned.charge=true end
        if busy or a.egg then return nil end
        if now<untilTime then return arrival end
        if not zone and a.z>126 then
            if not learned.move then return tip("move",if pad then "Palanca izquierda  ·  Explora" else "WASD  ·  Explora",now) end
            if a.ground and not learned.run then return tip("run",if pad then "Mantén RB para correr" else "Mantén Shift para correr",now) end
        end
        local near=false
        if not zone then
            for _,p in bugs do
                if (p.X-a.x)^2+(p.Z-a.z)^2<14^2 then near=true;break end
            end
        end
        if near or zone then
            if not learned.lock and a.bugs==0 and (a.ground or not learned.flap) then
                local text=tip("lock",if pad then "LB  ·  Fija un objetivo" else "Tab  ·  Fija un objetivo",now)
                if text then return text end
            end
            if not a.ground and a.y>2 and not learned.dive then
                return tip("dive",if pad then "B  ·  Cae sobre el objetivo" else "Shift  ·  Cae sobre el objetivo",now)
            end
        end
        if not learned.flap and a.z<130 then
            return tip("flap",if pad then "A  ·  Aletea para despegar" else "Espacio  ·  Aletea para despegar",now)
        end
        if not zone and a.z<111 and a.z>36 and a.y<5 and math.abs(a.x)<24 then
            local text=tip("climb",if pad then "Pulsa A varias veces para subir" else "Pulsa Espacio varias veces para subir",now)
            if text then return text end
        elseif a.y>6 then learned.climb=true end
        if not zone and not looked and a.z<108 and a.z>30 and a.ground then
            local text=tip("camera",if pad then "Palanca derecha  ·  Mira alrededor" else "Q / E  ·  Gira la cámara",now)
            if text then return text end
        end
        if a.bugs>0 or a.reward>0 or zone then
            if not learned.power then
                return tip("power",if pad then "X  ·  Usa tu poder" else "F  ·  Usa tu poder",now)
            elseif a.mana>=sim.fullCost then
                return tip("charge",if pad then "Mantén X para cargar y suelta" else "Mantén F para cargar y suelta",now)
            end
        end
        return nil
    end
end
