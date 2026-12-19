-- One co-operative puzzle per server. A negative signal is the start tick.
local Royal={
    x=-103,z=-98,radius=55,flag=16,
    stones={{x=-103,z=-82},{x=-112,z=-87},{x=-94,z=-87}},
    reveal=2,party=20,cooldown=45,timeout=24,
}
function Royal.near(a,radius)
    return (a.x-Royal.x)^2+a.y^2+(a.z-Royal.z)^2<=radius^2
end
function Royal.new(sim)
    local signal,deadline=0,0
    return function(list,tick)
        if tick>=deadline then
            if signal<0 then
                signal,deadline=3,tick+Royal.cooldown*60
            else
                signal,deadline=0,math.huge
            end
        end
        if signal==3 then return signal end
        if signal>=0 then
            for _,a in list do
                if a.id==0 or not sim.active(a) or not a.ground or a.egg or a.defeat>0
                    or a.py<=0 or a.y~=0 or a.stun>0 or not Royal.near(a,21) then continue end
                local found=false
                for i,p in Royal.stones do
                    if (a.x-p.x)^2+(a.z-p.z)^2>2.65^2 then continue end
                    if i==signal+1 then signal=i
                    elseif i~=signal then signal=if i==1 then 1 else 0 end
                    deadline=tick+Royal.timeout*60
                    if signal==3 then
                        signal,deadline=-tick,tick+(Royal.reveal+Royal.party)*60
                    end
                    found=true
                    break
                end
                if found then break end
            end
        end
        if signal<0 then
            for _,a in list do
                if a.id~=0 and sim.active(a) and a.defeat==0 and Royal.near(a,Royal.radius)
                    and not bit32.btest(a.discovered,Royal.flag) then
                    a.discovered=bit32.bor(a.discovered,Royal.flag)
                    if a.decor==0 then a.decor=4 end
                end
            end
        end
        return signal
    end
end
return Royal
