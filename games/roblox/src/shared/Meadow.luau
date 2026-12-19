-- Both sides reconstruct the same routes. Only the server resolves pickups.
local Meadow={}
Meadow.__index=Meadow
function Meadow.new(sim)
    local self=setmetatable({sim=sim,stops={},items={},untilTick={},goals={},mask=""},Meadow)
    local function add(kind,x,y,z)
        table.insert(self.items,{kind=kind,x=x,y=y,z=z})
    end
    -- Short climbs, then longer sight lines towards the four landmarks.
    for route=0,7 do
        local a=route*math.pi/4
        for _,d in {20,36,58,82,108,134,161,190} do
            local x,z=math.sin(a)*d,math.cos(a)*d
            if route==0 and d>135 or route==4 and d>161 then continue end
            if sim.floor(x,40,z)==0 and sim.routes.risk(x,z,2)=="" then add("wing",x,1.2,z) end
        end
    end
    local summit={[5]=true,[8]=true,[12]=true,[14]=true,[16]=true,[17]=true,[18]=true,
        [24]=true,[26]=true,[28]=true,[33]=true}
    for i,p in sim.pads do
        if p.route then
            add(if p.y>=40 or p.y==22 then "gem" else "wing",p.x,p.y+1.3,p.z)
            continue
        end
        add("wing",p.x-3,p.y+1.3,p.z)
        add(if summit[i] then "gem" else "wing",p.x+3,p.y+1.3,p.z)
    end
    for _,x in {-54,-18,18,54} do
        for _,z in {230,220,202,193} do add("wing",x,1.2,z) end
    end
    for _,p in {{0,1.2,200},{0,1.2,194},{0,1.2,188},{0,1.2,182},{-3,3,166},
        {-32,6,155},{-66,15,134},{-102,15,109},{-136,10,82},{-148,6,46},
        {52,5,152},{88,10,110},{111,12,77},{122,9,44},
        {126,1.2,13},{140,1.2,12},{151,1.2,6},{153,1.2,-12},{132,1.2,-20},
        {-74,5,-58},{-92,8,-80},{-121,12,-92},{86,5,-67},{127,15,-85},
        {-5,2,-173},{-90,1.2,1},{-112,1.2,0},{101,1.2,0}} do
        add("wing",p[1],p[2],p[3])
    end
    add("wing",0,1.4,sim.fallsZ-8)
    add("gem",451,1.1,2)
    self.items[#self.items].sealed=true
    add("gem",62,1.4,-239)
    add("gem",590,1.4,-18)
    self.items[#self.items].treasure=true
    for _,pos in {{412,0},{433,12},{449,24},{467,35},{485,49},{506,47},{505,32},{507,23},{503,-24},{505,-43},{525,-41},{568,-16},{598,-29}} do
        add("wing",pos[1],sim.routes.height(pos[1],pos[2])+1.3,pos[2])
    end
    add("gem",-195,1.4,-89)
    for _,p in {{0,-226},{9,-226},{23,-229},{59,-226},{215,-15},{235,-7},{253,0}} do
        add("wing",p[1],1.3,p[2])
    end
    for _,home in {{0,174},{1,165},{-1,156},{-46,176},{47,176},{7,7},{-60,16},{108,13},{-11,-54},{21,67},{-140,-30}} do
        for side=-1,1,2 do add("bug",home[1]+side*3,.97,home[2]+side*2) end
    end
    for _,p in sim.rocks do
        if p.ruin then add(if p.y==8 then "gem" else "wing",p.x,p.y+1.3,p.z) end
    end
    for _,p in self.items do
        p.personal=p.kind=="gem" and not sim.zone(p.x,p.z)
    end
    self.personal=setmetatable({},{__mode="k"})
    self.current,self.active={},{}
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

local function grant(a,gem,cost,bug)
    a.loot+=1
    a.prize=if gem then 2 else 1
    if gem then a.mana,a.energy,a.primed=100,100,true else a.mana=math.min(100,a.mana+cost) end
    if not bug then a.points+=if gem then 5 else 1 end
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

function Meadow:maskFor(a)
    local own=self.personal[a]
    if not own then return self.mask end
    if own.base~=self.mask then
        local mask=self.mask
        for i in own.deadlines do mask=mask:sub(1,i-1).."0"..mask:sub(i+1) end
        own.mask,own.base=mask,self.mask
    end
    return own.mask
end

function Meadow:step(list,tick)
    local dirty=self.mask==""
    -- Rebuild the ordered short list only when a rider changes cells.
    local refresh=#list~=#self.current
    for j,a in list do
        if self.current[j]~=self.sim.cell(a.x,a.z) then refresh=true;break end
    end
    if refresh then
        table.clear(self.current)
        table.clear(self.active)
        for j,a in list do self.current[j]=self.sim.cell(a.x,a.z) end
        for i,p in self.items do
            for _,a in list do
                local cx,cz=math.floor(a.x/32)*32+16,math.floor(a.z/32)*32+16
                -- Half a cell + 12 studs of blast + 2 studs of patrol.
                if math.abs(cx-p.x)<=31 and math.abs(cz-p.z)<=31 then
                    table.insert(self.active,i)
                    break
                end
            end
        end
    end
    for i,deadline in self.untilTick do
        if tick>=deadline then self.untilTick[i]=nil;dirty=true end
    end
    for a,own in self.personal do
        for i,deadline in own.deadlines do
            if tick>=deadline then own.deadlines[i],own.base=nil,nil end
        end
        if not next(own.deadlines) then self.personal[a]=nil end
    end
    for key,deadline in self.stops do
        if tick>=deadline+36 then self.stops[key]=nil end
    end
    for _,i in self.active do
        if self.untilTick[i] then continue end
        local p=self.items[i]
        local bug=p.kind=="bug"
        if not bug and tick%3~=0 then continue end
        local key=if bug then tostring(i) else ""
        local stop=self.stops[key]
        local x,z=Meadow.position(p,i,tick,stop)
        if bug and self.sim.routes.risk(x,z,0)~="" then
            self.stops[key]=nil
            self.untilTick[i]=tick+180
            dirty=true
            continue
        end
        for _,a in list do
            if a.defeat>0 or a.wet>0 then continue end
            if not self.sim.active(a) then continue end
            if p.personal and (a.id==0 or (self.personal[a] and self.personal[a].deadlines[i])) then continue end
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
                local gem=a.bugs%6==0
                grant(a,gem,self.sim.cost,true)
                self.sim.chain(a,true)
            else
                if p.sealed then
                    if a.egg or a.power~=2 or not a.pulse or not a.ground or dx*dx+dz*dz>25 then continue end
                elseif a.egg or dx*dx+dz*dz+(a.y+1.2-p.y)^2>2.25^2 then continue end
                grant(a,p.kind=="gem",self.sim.cost)
                if p.treasure and bit32.band(a.discovered,8)==0 then
                    a.points+=45
                    a.discovered=bit32.bor(a.discovered,8)
                    a.prize=3
                end
            end
            if p.personal then
                local own=self.personal[a] or {deadlines={}}
                own.deadlines[i],own.base=tick+60*32,nil
                self.personal[a]=own
                continue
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
