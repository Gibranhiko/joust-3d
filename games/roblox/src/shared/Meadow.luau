-- Both sides reconstruct the same routes. Only the server resolves pickups.
local Meadow={}
Meadow.__index=Meadow
function Meadow.new(sim)
    local self=setmetatable({sim=sim,items={},untilTick={},goals={},mask=""},Meadow)
    local function add(kind,x,y,z)
        table.insert(self.items,{kind=kind,x=x,y=y,z=z})
    end
    for route=0,7 do
        local a=route*math.pi/4
        for j=1,7 do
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
    add("gem",0,1.4,-116)
    for _,home in {{0,118},{-32,112},{40,99},{7,7},{-32,16},{40,13},{-11,-54},{21,67},{-66,-30}} do
        for side=-1,1,2 do add("bug",home[1]+side*3,.97,home[2]+side*2) end
    end
    return self
end

function Meadow.position(p,i,tick)
    if p.kind~="bug" then return p.x,p.z end
    local t=tick/60+i*2
    return p.x+2*math.sin(t*.84),p.z+1.45*math.cos(t)
end

function Meadow:target(a,tick)
    local seek=a.mana<26 and (tick+a.i*83)%480<265
    if not seek and (tick+a.i*260)%1080>(if a.i==4 then 320 elseif a.i==2 then 120 else 210) then return nil end
    if not self.goals[a.i] or self.untilTick[self.goals[a.i]] or tick%30<6 then
        local best,score=nil,math.huge
        for i,p in self.items do
            if not self.sim.inside(self.sim.home(a.i),p.x,p.z) then continue end
            if self.untilTick[i] or p.kind=="bug" or (not seek and i%8~=a.i) then continue end
            local d=(p.x-a.x)^2+(p.z-a.z)^2+2*(p.y-a.y)^2
            if d>4 and d<score then best,score=i,d end
        end
        self.goals[a.i]=best
    end
    local id=self.goals[a.i]
    if id and not self.untilTick[id] then return self.items[id] end
    return nil
end

local function grant(a,gem)
    a.loot+=1
    a.prize=if gem then 2 else 1
    if gem then a.mana,a.energy,a.primed=100,100,true else a.mana=math.min(100,a.mana+20) end
    a.points+=if gem then 5 else 1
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
        local x,z=Meadow.position(p,i,tick)
        for _,a in list do
            if a.egg or math.abs(a.x-x)>2.35 or math.abs(a.z-z)>2.35 then continue end
            if bug then
                if a.py<p.y or a.y>=p.y or a.vy>=0 then continue end
                local t=(a.py-p.y)/(a.py-a.y)
                if (a.px+(a.x-a.px)*t-x)^2+(a.pz+(a.z-a.pz)*t-z)^2>2.15^2 then continue end
                a.vy,a.y,a.ground,a.dive,a.meteor=12,p.y,false,false,false
                a.bugs+=1
                a.points+=2
                grant(a,a.bugs%6==0)
            else
                if (a.x-x)^2+(a.z-z)^2+(a.y+1.2-p.y)^2>2.25^2 then continue end
                grant(a,p.kind=="gem")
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
