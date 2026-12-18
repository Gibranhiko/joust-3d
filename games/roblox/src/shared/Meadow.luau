-- Both sides reconstruct the same routes. Only the server resolves pickups.
local Meadow={}
Meadow.__index=Meadow
function Meadow.new(sim)
    local self=setmetatable({sim=sim,stops={},items={},untilTick={},goals={},mask=""},Meadow)
    local function add(kind,x,y,z)
        table.insert(self.items,{kind=kind,x=x,y=y,z=z})
    end
    for route=0,7 do
        local a=route*math.pi/4
        for j=1,7 do
            -- Trade two generic pickups per spoke for the guided climbs below.
            if j==3 or (route%2==0 and j==6) or (route%2==1 and j==4) then continue end
            local d=10+j*10
            local x,z=math.sin(a)*d,math.cos(a)*d
            local y=1.2
            if route%2==1 then y+=math.max(0,j-2)*1.8 end
            for _,p in sim.pads do
                if (x-p.x)^2+(z-p.z)^2<(p.r+1)^2 and y>p.y-4 then y=p.y+1.3 end
            end
            add("wing",x,y,z)
        end
    end
    for i,p in sim.pads do
        add("wing",p.x-3,p.y+1.3,p.z)
        add(if i==5 or i==8 or i>=11 then "gem" else "wing",p.x+3,p.y+1.3,p.z)
    end
    for _,p in {{0,1.2,138},{0,1.2,132},{0,1.2,126},{-3,3,110},{3,7,90},{3,11,70},{1,15,50},
        {-23,7,100},{-54,15,87},{-82,8,-44},{82,12,-54},{-5,2,-97}} do
        add("wing",p[1],p[2],p[3])
    end
    -- Climb through the grove, then follow the ridge to the falls.
    for _,p in {{-14,6,100},{-32,9,98},{-58,17,82},{-75,14,58},{-62,12,16},
        {-56,14,-9},{-34,9,-35},{-17,14,-52},{-4,18,-66},{7,13,-88},
        {24,6,24},{32,10,28},{43,12,28},{64,9,14},{78,8,-31},{88,20,-65}} do
        add("wing",p[1],p[2],p[3])
    end
    add("gem",0,1.4,-116)
    for _,home in {{0,118},{-32,112},{40,99},{7,7},{-32,16},{40,13},{-11,-54},{21,67},{-66,-30}} do
        for side=-1,1,2 do add("bug",home[1]+side*3,.97,home[2]+side*2) end
    end
    return self
end

Meadow.freeze=90
function Meadow.position(p,i,tick,stop)
    if p.kind~="bug" then return p.x,p.z end
    if stop then
        -- Ease back onto the original route over the guard window.
        tick=if tick<stop then stop-Meadow.freeze else tick-math.max(0,Meadow.freeze-(tick-stop)*2.5)
    end
    local t=tick/60+i*2
    return p.x+2*math.sin(t*.84),p.z+1.45*math.cos(t),t
end

function Meadow:target(a,tick)
    local seek=a.mana<=self.sim.cost and (tick+a.i*83)%480<265
    if not seek and (tick+a.i*260)%1080>(if a.i==4 then 320 else 210) then return nil end
    if not self.goals[a.i] or self.untilTick[self.goals[a.i]] or tick%30<6 then
        local best,score=nil,math.huge
        local home=self.sim.home(a.i)
        for i,p in self.items do
            if self.untilTick[i] or p.kind=="bug" or (not seek and i%8~=a.i) then continue end
            if not self.sim.near(home,p.x,p.z,8) then continue end
            local zone=self.sim.zone(p.x,p.z)
            if zone and zone~=home then continue end
            local d=(p.x-a.x)^2+(p.z-a.z)^2+2*(p.y-a.y)^2
            if d>4 and d<score then best,score=i,d end
        end
        self.goals[a.i]=best
    end
    local id=self.goals[a.i]
    if id and not self.untilTick[id] then return self.items[id] end
    return nil
end

local function grant(a,gem,cost)
    a.loot+=1
    a.prize=if gem then 2 else 1
    if gem then a.mana,a.energy,a.primed=100,100,true else a.mana=math.min(100,a.mana+cost) end
    a.points+=if gem then 5 else 1
end

local function affects(sim,a,dx,dz)
    if a.egg or a.stun>0 or sim.protected(a) then return false end
    local dash=a.power==3 and a.boost>0
    if not dash and not a.pulse then return false end
    local radius=if dash then 2.2 else sim.powerRange(a.power,a.strong)
    if dx*dx+dz*dz>radius*radius then return false end
    if dash and dx*math.sin(a.yaw)+dz*math.cos(a.yaw)<0 then return false end
    local y=if a.power==1 then math.min(a.windY,a.y) else a.y
    return y<=(if dash then 2 else 4) and sim.floor(a.x,a.y,a.z)==0
end

function Meadow:step(list,tick)
    local dirty=self.mask==""
    for i,p in self.items do
        if self.untilTick[i] then
            if self.untilTick[i]>tick then continue end
            self.untilTick[i]=nil
            dirty=true
        end
        local bug=p.kind=="bug"
        if not bug and tick%3~=0 then continue end
        local key=if bug then tostring(i) else ""
        local stop=self.stops[key]
        if stop and tick>=stop+36 then self.stops[key],stop=nil,nil end
        local x,z=Meadow.position(p,i,tick,stop)
        for _,a in list do
            if a.defeat>0 then continue end
            local dx,dz=a.x-x,a.z-z
            if bug and not stop and (a.pulse or a.boost>0) and affects(self.sim,a,dx,dz) then
                stop=tick+Meadow.freeze
                self.stops[key]=stop
                a.strike+=1
                if a.power==3 then self.sim.dashRebound(a) end
            end
            if math.abs(dx)>3.4 or math.abs(dz)>3.4 then continue end
            if bug then
                local stomp=false
                if not a.egg and a.stun==0 and a.py>=p.y and a.y<p.y and a.py>a.y then
                    local t=(a.py-p.y)/(a.py-a.y)
                    stomp=(a.px+(a.x-a.px)*t-x)^2+(a.pz+(a.z-a.pz)*t-z)^2<=self.sim.reach.bug^2
                end
                if not stomp then
                    if stop and tick<stop then continue end
                    local d=math.sqrt(dx*dx+dz*dz)
                    if d<1.6 and a.y<p.y and a.bump==0 and a.safe==0 and not a.meteor and a.boost==0 then
                        if d<.001 then dx,dz,d=0,1,1 end
                        local gentle=self.sim.garden(x,z) or a.egg
                        local k=(if gentle then 10 else 16)/d
                        a.vx,a.vz,a.vy,a.ground,a.bump=dx*k,dz*k,if gentle then 4 else 6,false,1.2
                        if not gentle then a.energy=math.max(0,a.energy-10) end
                    end
                    continue
                end
                -- An in-flight dive command can outlive the stomp on the server.
                a.spring,a.releaseDive=.2,a.dive
                a.vy,a.y,a.ground,a.dive,a.meteor=16,p.y,false,false,false
                self.stops[key]=nil
                a.bugs+=1
                a.points+=2
                grant(a,a.bugs%6==0,self.sim.cost)
            else
                if a.egg or dx*dx+dz*dz+(a.y+1.2-p.y)^2>2.25^2 then continue end
                grant(a,p.kind=="gem",self.sim.cost)
            end
            self.untilTick[i]=tick+60*(if bug then 16 elseif p.kind=="gem" then 32 else 12)
            dirty=true
            break
        end
    end
    if dirty then
        local bits={}
        for i=1,#self.items do bits[i]=if self.untilTick[i] then "0" else "1" end
        self.mask=table.concat(bits)
    end
end
return Meadow
