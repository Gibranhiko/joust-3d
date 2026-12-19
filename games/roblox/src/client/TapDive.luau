-- Screen distances in UI pixels. A drag stays a drag even if the finger returns.
local Tap={}
function Tap.dragged(dx,dy,short)
    local slop=math.clamp(short*.023,9,15)
    return dx*dx+dy*dy>slop*slop
end
function Tap.quick(elapsed,dragged)
    return not dragged and elapsed>=0 and elapsed<=.24
end
function Tap.radius(short)
    return math.clamp(short*.073,26,43)
end
function Tap.ready(a)
    return not a.egg and a.defeat==0 and a.wet==0 and not a.ground and a.stun==0 and a.spring==0
        and not a.meteor and a.boost==0 and not a.releaseDive and a.grace<=.15
end

local function slab(lo,hi,a,b,mn,mx)
    if math.abs(b-a)<.0001 then
        if a<mn or a>mx then return 1,0 end
        return lo,hi
    end
    local u,v=(mn-a)/(b-a),(mx-a)/(b-a)
    return math.max(lo,math.min(u,v)),math.min(hi,math.max(u,v))
end

function Tap.blocked(sim,x,y,z,u,v,w)
    for _,p in sim.pads do
        if sim.crosses(x,y,z,u,v,w,p.x,p.y,p.z,p.r,sim.depth) then return true end
    end
    for _,p in sim.rocks do
        if sim.crosses(x,y,z,u,v,w,p.x,p.y,p.z,p.r,p.y) then return true end
    end
    if math.max(x,u)>470 or math.min(z,w)<-180 then
        for _,b in sim.routes.blocks do
            local lo,hi=slab(0,1,x,u,b[1],b[2])
            if lo>hi then continue end
            lo,hi=slab(lo,hi,z,w,b[3],b[4])
            if lo>hi then continue end
            lo,hi=slab(lo,hi,y,v,b[5],b[6])
            if lo<=hi then return true end
        end
    end
    if math.min(y,v)<12 then
        for j=1,7 do
            local t=j/8
            if y+(v-y)*t<sim.routes.height(x+(u-x)*t,z+(w-z)*t) then return true end
        end
    end
    return false
end
return Tap
