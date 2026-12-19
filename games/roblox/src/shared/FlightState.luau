-- Each packet stands alone, even after joining mid-match or replacing a bot.
-- Only omit scalar values equal to the shared initial state, never the last packet.
local FlightState={}
local private={history=true,discovered=true,profileState=true,savePending=true,favorite=true,
    prefs=true,learned=true,best=true,returning=true,started=true}

-- Reliable Flight events carry a private snapshot on the first packet and on changes.
function FlightState.changes(a,cache)
    local changed=false
    for k in private do
        if k~="started" and cache[k]~=a[k] then cache[k]=a[k];changed=true end
    end
    return if changed then cache else nil
end

function FlightState.new(sim)
    local defaults=sim.new(1,0)
    local function pack(list)
        local out=table.create(#list)
        for i,rider in list do
            local fields={i=i}
            for key,value in rider do
                if value~=defaults[key] and (rider.id==0 or not private[key]) then fields[key]=value end
            end
            if rider.id~=0 then fields.discovered=bit32.band(rider.discovered,8) end
            out[i]=fields
        end
        return out
    end
    local function unpackState(list)
        for i,fields in list do
            local rider=table.clone(defaults)
            for key,value in fields do rider[key]=value end
            list[i]=rider
        end
        return list
    end
    return pack,unpackState
end

return FlightState
