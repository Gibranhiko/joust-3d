-- Each packet stands alone, even after joining mid-match or replacing a bot.
-- Only omit scalar values equal to the shared initial state, never the last packet.
local FlightState={}

function FlightState.new(sim)
    local defaults=sim.new(1,0)
    local function pack(list)
        local out=table.create(#list)
        for i,rider in list do
            local fields={i=i}
            for key,value in rider do
                if value~=defaults[key] then fields[key]=value end
            end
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
