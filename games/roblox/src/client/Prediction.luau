-- Replay only unacknowledged movement. Contacts, rewards and respawns stay on the server.
local Prediction={}
-- Keep taps through slow Studio frames without retaining a disconnected session.
local MAX_STEPS=72

function Prediction.new(sim)
    local pending={}
    local rider,confirmed
    local carry,seq=0,0
    local dx,dy,dz=0,0,0
    local function confirm(a)
        if a==confirmed then return end
        local changed=not confirmed or confirmed.egg~=a.egg or confirmed.hit~=a.hit
            or (confirmed.defeat>0)~=(a.defeat>0)
        confirmed=a
        local previous=rider
        rider=table.clone(a)
        if changed then
            table.clear(pending)
            dx,dy,dz,carry=0,0,0,0
            return
        end
        while pending[1] and pending[1].seq<=a.ack do
            table.remove(pending,1)
        end
        for _,cmd in pending do sim.preview(rider,cmd) end
        dx+=previous.x-rider.x
        dy+=previous.y-rider.y
        dz+=previous.z-rider.z
        if dx*dx+dy*dy+dz*dz>9 then dx,dy,dz=0,0,0 end
        if rider.ground or rider.wet>0 or previous.wet>0 then dy=0 end
    end

    local function advance(a,input,dt)
        confirm(a)
        carry+=math.min(dt,.25)
        local first=true
        -- An edge can borrow the next step, never a second one before time catches up.
        while carry>=sim.dt-1e-9 or (first and carry>1e-9 and (input.tap or input.use or (input.dive and not rider.dive))) do
            carry-=sim.dt
            seq+=1
            local cmd={seq=seq,x=input.x,z=input.z,run=input.run,dive=input.dive,
                hold=input.hold,tap=first and input.tap,use=first and input.use}
            if #pending>=MAX_STEPS then table.remove(pending,1) end
            table.insert(pending,cmd)
            sim.preview(rider,cmd)
            first=false
        end
        local decay=math.exp(-dt*20)
        dx,dy,dz=dx*decay,dy*decay,dz*decay
        local view=table.clone(rider)
        view.x,view.z=view.x+dx,view.z+dz
        if view.wet==0 then view.y=math.max(sim.routes.sea,view.y+dy) end
        return view,seq,not first
    end
    return advance
end
return Prediction
