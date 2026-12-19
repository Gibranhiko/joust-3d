-- Session-only hints. Read snapshots, never pause the simulation or gate a route.
return function(sim,bugs,aim,progress)
    local learned,shown={},{}
    local skills={"move","run","flap","dive","power","climb","bug","camera"}
    local restored=false
    local zone,arrival,untilTime=nil,nil,0
    local function tip(id,text,now)
        if learned[id] then return nil end
        if not shown[id] or now-shown[id]>22 then shown[id]=now end
        if now-shown[id]<6 then return text end
        return nil
    end
    return function(a,pad,busy,looked,touch)
        if not restored then
            for i,name in skills do learned[name]=bit32.extract(progress.learned,i-1)==1 end
            restored=true
        end
        local now=os.clock()
        local current=sim.zone(a.x,a.z) or (sim.territory(a) and "chase")
        if current~=zone then
            zone=current
            arrival=if not zone then "Exploración"
                elseif zone=="chase" then "Persecución  ·  Aléjate para salir"
                elseif zone==sim.duel then "Duelo  ·  Pisa al rival y atrapa el huevo"
                else "Pisa al rival y roba el poder del huevo"
            untilTime=now+2
        end
        local speed=a.vx*a.vx+a.vz*a.vz
        if speed>2 then learned.move=true end
        if a.ground and speed>64 then learned.run=true end
        if a.beat>0 then learned.flap=true end
        if a.dive and not a.meteor then learned.dive=true end
        if a.casts>0 then learned.power=true end
        if a.bugs>0 then learned.bug=true end
        if a.y>6 then learned.climb=true end
        if looked then learned.camera=true end
        if progress.learned~=255 then
            for i,name in skills do
                if learned[name] then progress.learned=bit32.bor(progress.learned,2^(i-1)) end
            end
        end
        if busy or a.egg or a.offer>0 then return nil end
        if now<untilTime then return arrival end
        if a.history+a.points<100 and learned.move and not zone and sim.garden(a.x,a.z) and a.points<5 then
            local goal=tip("nest","Suma 100 puntos para mejorar tu nido",now)
            if goal then return goal end
        elseif a.points>=5 or a.history>0 then learned.nest=true end
        if not zone and sim.garden(a.x,a.z) then
            if not learned.move then return tip("move",if touch then "Mueve la palanca para explorar" elseif pad then "Palanca izquierda  ·  Explora" else "WASD  ·  Explora",now) end
            if a.ground and not learned.run then return tip("run",if touch then "Lleva la palanca al borde para correr" elseif pad then "Mantén RB para correr" else "Mantén Shift para correr",now) end
        end
        local near=false
        if not zone then
            for _,p in bugs do
                if (p.X-a.x)^2+(p.Z-a.z)^2<14^2 then near=true;break end
            end
        end
        if near and a.bugs==0 and not learned.bug then
            local bug=tip("bug","Cáele encima a la catarina  ·  +3 pts",now)
            if bug then return bug end
        end
        if near or zone then
            if aim.point and not a.ground and not learned.dive then
                return tip("dive",if touch then "Toca al rival o la catarina para caer" elseif pad then "B  ·  Picada hacia la mira" else "Shift  ·  Picada hacia la mira",now)
            end
        end
        if not learned.flap and a.z<130+sim.valleyOffset then
            return tip("flap",if touch then "Toca Aletear para despegar" elseif pad then "A  ·  Aletea para despegar" else "Espacio  ·  Aletea para despegar",now)
        end
        if not zone and a.z<111+sim.valleyOffset and a.z>36 and a.y<5 and math.abs(a.x)<24 then
            local text=tip("climb",if touch then "Toca Aletear varias veces para subir" elseif pad then "Pulsa A varias veces para subir" else "Pulsa Espacio varias veces para subir",now)
            if text then return text end
        end
        if not zone and not learned.camera and a.z<108+sim.valleyOffset and a.z>30 and a.ground then
            local text=tip("camera",if touch then "Arrastra para girar la cámara" elseif pad then "Palanca derecha  ·  Mira alrededor" else "Q / E  ·  Gira la cámara",now)
            if text then return text end
        end
        if a.primed then return tip("gold",if touch then "Poder dorado listo" elseif pad then "X  ·  Poder dorado listo" else "F  ·  Poder dorado listo",now) end
        if a.power==0 and (a.bugs>0 or zone) then
            if not learned.power then
                return tip("power",if touch then "Toca Poder para usarlo" elseif pad then "X  ·  Usa tu poder" else "F  ·  Usa tu poder",now)
            end
        end
        return nil
    end
end
