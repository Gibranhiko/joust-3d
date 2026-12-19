--!nonstrict
-- Coordinates are island units, time in seconds. The server owns every contact.
local Sim = {}
local dt = 1/60
Sim.dt = dt
local motion=table.freeze({
    walk=7,run=16,air=19,groundRate=21,turn=19,brake=11,
    gravity=36,terminal=25,dive=54,diveRate=15,flap=9.4,tap=.16,hold=.30,
})
Sim.motion=motion
Sim.reach=table.freeze({height=2.55,normal=1.70,dive=2.10,edge=2.20,bug=2.15})
local reach=Sim.reach
-- Whole steps keep the three recovery taps and the immunity window deterministic.
local durations={[0]=18,39,48,33}
function Sim.canShake(a)
    return a.stun>0 and a.shake>0
end
local function dizzy(b,steps)
    b.stun,b.guard=steps,steps+36
    b.shake=if steps>=33 then steps//2 else 0
    b.buffer,b.boost,b.meteor,b.dive,b.pulse=0,0,false,false,false
    b.impactId+=1
end
function Sim.diveVelocity(v)
    return -motion.dive+(math.min(-18,v)+motion.dive)*math.exp(-motion.diveRate*dt)
end
function Sim.diveTime(gap,v)
    for step=1,40 do
        v=Sim.diveVelocity(v)
        gap+=v*dt
        if gap<=0 then return step*dt end
    end
    return 40*dt
end
local routes
Sim.fallSteps=90
Sim.valleyOffset=56
Sim.forest={x=-142,z=-5}
Sim.fallsZ=-186
Sim.duel={x=0,z=0,r=29}
Sim.arena={x=140,z=0,r=37}
Sim.portal={x=10,z=132+Sim.valleyOffset,r=3.4,h=8}
Sim.returnGate={x=Sim.arena.x+5.5,z=56,r=3.4,h=8}
function Sim.gate(z,x)
    if x and x>390 then return routes.gate end
    return if z>(Sim.portal.z+Sim.returnGate.z)*.5 then Sim.portal else Sim.returnGate
end
function Sim.garden(x,z)
    return z>=85+Sim.valleyOffset and math.abs(x)<=72
end
-- Cylinders shared by camera and combat checks, including nearly horizontal rays.
function Sim.crosses(ax,ay,az,bx,by,bz,x,y,z,r,depth)
    local dx,dy,dz=bx-ax,by-ay,bz-az
    local low,high=0,1
    if math.abs(dy)<.001 then
        if ay>y or ay<y-depth then return false end
    else
        local u,v=(y-ay)/dy,(y-depth-ay)/dy
        low,high=math.max(0,math.min(u,v)),math.min(1,math.max(u,v))
        if low>high then return false end
    end
    local t=math.clamp(((x-ax)*dx+(z-az)*dz)/math.max(.0001,dx*dx+dz*dz),low,high)
    return (ax+dx*t-x)^2+(az+dz*t-z)^2<=r*r
end
function Sim.inside(zone,x,z)
    return (x-zone.x)^2+(z-zone.z)^2<=zone.r^2
end
function Sim.zone(x,z)
    if Sim.inside(Sim.duel,x,z) then return Sim.duel end
    if Sim.inside(Sim.arena,x,z) then return Sim.arena end
    return nil
end
function Sim.home(i)
    return if i==2 then Sim.duel else Sim.arena
end
-- Only an entrant carries combat past the painted line. Numeric IDs survive replication.
local zones={Sim.duel,Sim.arena}
Sim.margin=15
function Sim.near(zone,x,z,extra)
    return (x-zone.x)^2+(z-zone.z)^2<=(zone.r+extra)^2
end
function Sim.territory(a)
    return zones[a.fight]
end
local function track(a)
    local current=Sim.zone(a.x,a.z)
    if current and (a.id~=0 or current==Sim.home(a.i)) then
        if zones[a.fight]~=current then a.chase=0 end
        a.fight=if current==Sim.duel then 1 else 2
    elseif a.fight~=0 then
        -- A launch alone can carry an egg 23 studs. Allow its attacker to follow.
        local extra=if a.egg or a.chase>0 then 30 else Sim.margin
        if current or not Sim.near(zones[a.fight],a.x,a.z,extra) then
            a.fight,a.chase=0,0
        end
    end
end
function Sim.active(a)
    return not a.profileState or (a.profileState=="ready" and a.started==true)
end
function Sim.opponents(a,b)
    if a.wet>0 or b.wet>0 or a.defeat>0 or b.defeat>0 or a.fight==0 or a.fight~=b.fight then return false end
    if not Sim.active(a) or not Sim.active(b) then return false end
    if a.egg or b.egg then return true end
    local zone=zones[a.fight]
    return Sim.near(zone,a.x,a.z,Sim.margin) and Sim.near(zone,b.x,b.z,Sim.margin)
end
Sim.defeatSteps=150
Sim.revealSteps=21
Sim.cost=20
local bugPoints={3,5,8,12,15}
function Sim.chain(a,bug)
    a.combo+=1
    if a.id~=0 then a.best=math.max(a.best or 0,a.combo) end
    a.chainTime=2.5
    a.bonus=if bug then bugPoints[math.min(5,a.combo)] else math.min(30,10+5*(a.combo-1))
    a.points+=a.bonus
end
local function equip(a,id)
    a.power,a.strong,a.offer=id,false,0
    a.discovered=bit32.bor(a.discovered,2^(id-1))
end
local function collect(a,id)
    a.queued=false
    a.reward+=1
    a.offer=0
    a.mana=if a.power==id then 100 else math.min(100,a.mana+Sim.cost)
    if a.power==0 or a.id==0 then equip(a,id)
    elseif a.power~=id then
        a.offer=id
    end
end
local force={[0]=18,19,27,23}
local goldForce={[0]=24,25,34,29}
local range={[0]=4,6,9}
local goldRange={[0]=7,9,12}
function Sim.powerRange(id,strong)
    return (if strong then goldRange else range)[id]
end
function Sim.protected(a)
    return a.grace>0 or (a.safe>0 and (a.fight~=0 or Sim.zone(a.x,a.z)~=nil))
end
Sim.pads = {
    {x=-17,z=2,y=8,r=8},
    {x=15,z=-6,y=12,r=8.5},
    {x=-5,z=-23,y=17,r=7},
    {x=-80,z=-17,y=10,r=10},{x=-144,z=2,y=16,r=9},{x=-116,z=29,y=8,r=11},
    {x=108,z=-36,y=8,r=10},{x=134,z=-11,y=15,r=10},{x=122,z=28,y=11,r=9},
    {x=10,z=135,y=8,r=8},{x=-5,z=115,y=12,r=9},{x=8,z=-155,y=18,r=12},
    {x=-4,z=99+Sim.valleyOffset,y=4,r=8},{x=8,z=95,y=16,r=8},
    {x=-48,z=144,y=10,r=9},{x=-81,z=123,y=17,r=9},
    {x=153,z=-102,y=19,r=10},{x=-159,z=-105,y=14,r=10},
    {x=0,z=66,y=11,r=9},{x=-10,z=43,y=6,r=8},
    {x=-48,z=9,y=5,r=9},{x=-113,z=-20,y=14,r=9},
    {x=49,z=12,y=6,r=8},{x=80,z=-5,y=12,r=10},
    {x=9,z=-55,y=9,r=9},{x=-8,z=-88,y=13,r=10},{x=-4,z=-122,y=8,r=10},
    {x=-122,z=98,y=12,r=10},{x=-147,z=65,y=7,r=10},
    {x=116,z=-73,y=13,r=9},{x=-136,z=-63,y=9,r=11},
    {x=78,z=126,y=8,r=10},{x=99,z=92,y=14,r=9},{x=124,z=63,y=9,r=9},
}
Sim.depth=3.35
Sim.rocks={}
for i=1,16 do
    local a=math.pi*2*i/16
    -- Leave a full rider's clearance under the southern platform.
    local h=if i==5 or i==6 then 3.7 else 2+3*math.sin(i*4)^2
    table.insert(Sim.rocks,{x=Sim.arena.x+math.cos(a)*29,z=math.sin(a)*27,y=h,r=1.8})
end
-- Broken steps outside the duel circle leave the four radial paths open.
for _,site in {{-37,-18,2},{-34,-26,4},{-27,-33,6},{-19,-38,8},{26,31,3},{33,24,5}} do
    table.insert(Sim.rocks,{x=site[1],z=site[2],y=site[3],r=2.45,ruin=true})
end
local mill={x=-17,z=111+Sim.valleyOffset,y=11,r=2.7}
-- Index each collider in every touched cell, including the rider's rim.
local cells={}
local empty=table.freeze({})
function Sim.cell(x,z)
    return math.floor(x/32)*65536+math.floor(z/32)
end
local function index(p,depth)
    p.depth=depth
    local r=p.r+1
    for x=math.floor((p.x-r)/32),math.floor((p.x+r)/32) do
        for z=math.floor((p.z-r)/32),math.floor((p.z+r)/32) do
            local key=x*65536+z
            cells[key]=cells[key] or {}
            table.insert(cells[key],p)
        end
    end
end
for _,p in Sim.pads do index(p,Sim.depth) end
for _,p in Sim.rocks do index(p,p.y+1) end
index(mill,mill.y+1)
function Sim.configure(map)
    if routes then return end
    routes,Sim.routes,Sim.coast=map,map,map.coast
    for _,p in map.pads do
        table.insert(Sim.pads,p)
        index(p,Sim.depth)
    end
end
local function length(x,z)
    return math.sqrt(x*x+z*z)
end
local function damp(a,b,rate)
    return a+(b-a)*(1-math.exp(-rate*dt))
end
function Sim.floor(x:number,y:number,z:number):number
    local h=if routes.land(x,z,0) then routes.height(x,z) else routes.sea
    for _,p in cells[Sim.cell(x,z)] or empty do
        if p.y<=y+.01 and (x-p.x)^2+(z-p.z)^2<p.r^2 then h=math.max(h,p.y) end
    end
    return routes.floor(x,y,z,h)
end
-- One site per lane. The server chooses a row in each lane and rotates ownership.
Sim.sites={}
for id=1,8 do
    local lane=(id-1)%4
    Sim.sites[id]={id=id,x=lane*36-54,z=if id<=4 then 211 else 241}
end
Sim.nests={}
function Sim.layout(seed)
    for i=1,4 do
        local lane=(i-1+seed//16)%4
        local row=bit32.extract(seed,lane)
        Sim.nests[i]=Sim.sites[1+lane+4*row]
    end
end
Sim.layout(0)
Sim.threshold={100,500}
-- Leave clear sky for takeoff, including after egg capture.
local function spawnPoint(i,id,zone,site)
    if id and id~=0 then
        local x=({0,-4,4,-8})[i]
        if zone then return zone.x+x,zone.z+21,0 end
        local nest=Sim.sites[site] or Sim.nests[i]
        return nest.x,nest.z,0
    end
    local home=Sim.home(i)
    return home.x+({-9,0,9,-9})[i],if i==4 then 10 else -10,math.pi
end
function Sim.new(i:number,id:number?)
    local x,z,theta=spawnPoint(i,id)
    return {
        i=i,fight=0,chase=0,ack=0,id=id or 0,x=x,y=0,z=z,
        px=0,py=0,pz=0,vx=0,vy=0,vz=0,yaw=theta,energy=100,ground=true,dive=false,
        cause="",lastPush=0,pusher=0,pusherId=0,checkpointX=x,checkpointY=0,checkpointZ=z,
        history=0,nest=1,rest=0,building=0,needsRelease=false,
        site=if id and id~=0 then Sim.nests[i].id else 0,decor=0,favorite=0,
        points=0,kills=0,combo=0,egg=false,age=0,safe=2,grace=0,
        stun=0,guard=0,shake=0,skim=0,impactId=0,strike=0,knock=0,windY=0,spring=0,releaseDive=false,nextBeat=0,beat=0,buffer=0,hop=0,hit=0,reward=0,escaped=0,
        wet=0,heat=0,gateTime=0,power=0,offer=0,queued=false,discovered=0,original=0,bonus=0,chainTime=0,mana=100,primed=false,strong=false,boost=0,meteor=false,
        recovery=0,casts=0,loot=0,prize=0,bugs=0,pulse=false,bump=0,warps=0,lockout=0,defeat=0,captor=0,captorId=0,
    }
end
export type Rider=typeof(Sim.new(1,0))
export type Input={x:number,z:number,tap:boolean?,hold:boolean?,run:boolean?,dive:boolean?,use:boolean?,build:boolean?,accept:number?}
function Sim.available(list,a,site)
    if type(site)~="number" or not Sim.sites[site] then return false end
    for _,other in list do
        if other~=a and other.id~=0 and other.site==site then return false end
    end
    return true
end
function Sim.hasDecor(a,id)
    return id==0 or id==1 or (id==2 and a.nest>=2) or (id==3 and bit32.btest(a.discovered,8))
        or (id==4 and bit32.btest(a.discovered,16))
end
local function place(a,site)
    local n=Sim.sites[site]
    a.site,a.x,a.z=site,n.x,n.z
    a.px,a.pz,a.checkpointX,a.checkpointZ=n.x,n.z,n.x,n.z
end
function Sim.assignHome(list,a,loaded)
    local site=a.site
    if loaded and Sim.available(list,a,a.favorite) then site=a.favorite end
    if not Sim.available(list,a,site) then
        for id=1,#Sim.sites do
            if Sim.available(list,a,id) then site=id;break end
        end
    end
    place(a,site)
    if loaded then
        if not Sim.sites[a.favorite] then a.favorite=site end
        if not Sim.hasDecor(a,a.decor) then a.decor=0 end
    end
end
function Sim.chooseHome(list,a,site,decor)
    if a.id==0 or a.started or a.profileState~="ready" or not Sim.hasDecor(a,decor) then return false end
    if not Sim.available(list,a,site) then return false end
    if site~=a.site then
        place(a,site)
        a.favorite=site
    end
    a.decor=decor
    return true
end
function Sim.atHome(a:Rider):boolean
    local n=Sim.sites[a.site] or Sim.nests[a.i]
    return a.id~=0 and a.defeat==0 and not a.egg and a.ground and a.y<.1
        and (n.x-a.x)^2+(n.z-a.z)^2<=2.35^2
end
function Sim.unlocked(a:Rider):boolean
    local price=Sim.threshold[a.nest]
    return price~=nil and a.history+a.points>=price
end
function Sim.canBuild(a:Rider):boolean
    return Sim.atHome(a) and Sim.unlocked(a)
end
local function restAtHome(a:Rider,input:Input)
    if not input.build then a.needsRelease=false end
    if not Sim.atHome(a) or a.vx*a.vx+a.vz*a.vz>1 or a.boost>0 then
        a.rest,a.building=0,0
        return
    end
    a.rest=math.min(45,a.rest+1)
    if a.rest==45 then a.energy,a.mana=100,100 end
    if not input.build or a.needsRelease or not Sim.unlocked(a) then
        a.building=0
        return
    end
    a.building+=1
    if a.building>=60 then
        a.nest+=1
        a.building,a.needsRelease=0,true
    end
end

local function collide(a,p,old,ht,depth)
    if old>=p.y-.01 or a.y+ht<=p.y-depth then return end
    local dx,dz=a.x-p.x,a.z-p.z
    local limit=p.r+(if a.egg then .24 else .32)
    if dx*dx+dz*dz>=limit*limit then return end
    if old+ht<=p.y-depth+.001 and a.vy>0 then
        a.y,a.vy=p.y-depth-ht,-math.clamp(a.vy*.24,2,7)
        return
    end
    local d=length(dx,dz)
    if d<.001 then dx,dz,d=0,1,1 end
    local nx,nz=dx/d,dz/d
    local inward=math.min(0,nx*a.vx+nz*a.vz)
    a.x,a.z=p.x+nx*limit,p.z+nz*limit
    a.vx-=nx*inward
    a.vz-=nz*inward
end
local function fall(a,cause)
    if a.fight~=0 then
        -- A knockout inside a live fight should not send a player across the island.
        a.checkpointX,a.checkpointZ=spawnPoint(a.i,a.id,Sim.territory(a),a.site)
        a.checkpointY=0
    end
    a.wet,a.heat,a.gateTime=0,0,0
    if a.egg then a.power=a.original end
    a.cause,a.defeat,a.egg,a.ground=cause,Sim.fallSteps,false,false
    a.combo,a.fight,a.chase,a.stun,a.shake,a.guard,a.grace=0,0,0,0,0,0,0
    a.vx,a.vy,a.vz,a.boost,a.meteor,a.pulse,a.dive=0,0,0,0,false,false,false
    a.buffer,a.hop,a.spring,a.bump,a.knock,a.releaseDive=0,0,0,0,0,false
    a.captor,a.captorId=0,0
end
local function integrate(a)
    local old=a.y
    a.x+=a.vx*dt
    a.z+=a.vz*dt
    a.y+=a.vy*dt
    local ht=if a.egg then 2.2 else 3.4
    for _,p in cells[Sim.cell(a.x,a.z)] or empty do collide(a,p,old,ht,p.depth) end
    routes.walls(a,old,ht)
    local gate=Sim.gate(a.z,a.x)
    if a.id~=0 and not a.egg and a.lockout==0 and a.ground and a.vy<=0 and a.stun==0
        and a.lastPush==0 and a.bump==0 and a.grace==0 and a.boost==0 and not a.dive
        and math.abs(old-(gate.y or 0))<.05 and Sim.inside(gate,a.x,a.z) then
        a.gateTime+=1
        if a.gateTime>=36 then
            a.gateTime=0
            local destination=if gate==Sim.portal then Sim.arena else nil
            a.x,a.z,a.yaw=spawnPoint(a.i,a.id,destination,a.site)
            a.y,a.vx,a.vy,a.vz=0,0,0,0
            a.px,a.py,a.pz=a.x,0,a.z
            a.safe,a.lockout,a.warps=2,2,a.warps+1
            a.checkpointX,a.checkpointY,a.checkpointZ=a.x,0,a.z
            a.lastPush,a.pusher,a.pusherId=0,0,0
            a.boost,a.meteor,a.dive,a.buffer=0,false,false,0
        end
    else a.gateTime=0 end
    if a.x^2+a.z^2>routes.limit^2 then fall(a,"void");return end
    -- The shoreline has a solid face below grass level.
    if old<0 and routes.land(a.x,a.z,0) then
        a.x,a.z,a.vx,a.vz=a.px,a.pz,0,0
    end
    track(a)
    local floor=Sim.floor(a.x,old,a.z)
    a.ground=(a.y<=floor or (a.ground and floor>=0 and old-floor<.85)) and a.vy<=0
    if a.ground then
        a.y=floor
        if floor<=0 then
            local cause=routes.risk(a.x,a.z,0)
            if cause~="" then
                a.ground,a.combo,a.dive,a.meteor,a.boost,a.pulse=false,0,false,false,0,false
                a.vx,a.vz=a.vx*.35,a.vz*.35
                if cause=="water" then
                    a.wet,a.vy,a.buffer=90,0,0
                elseif a.heat==0 then
                    a.heat,a.vy,a.spring=2,16,.18
                else fall(a,cause) end
                return
            end
        end
        if not a.egg and a.id~=0 and a.stun==0 and a.fight==0 and a.lastPush==0 and a.safe==0 then
            if floor==0 and routes.risk(a.x,a.z,5)=="" and not routes.cave(a.x,a.y,a.z) then
                if (a.x-a.checkpointX)^2+(a.z-a.checkpointZ)^2>25 or a.checkpointY~=0 then
                    a.checkpointX,a.checkpointY,a.checkpointZ=a.x,0,a.z
                end
            elseif floor>0 then
                for _,p in cells[Sim.cell(a.x,a.z)] or empty do
                    if p.route and p.y==floor and (a.x-p.x)^2+(a.z-p.z)^2<(p.r-1)^2 then
                        a.checkpointX,a.checkpointY,a.checkpointZ=p.x,p.y,p.z
                    end
                end
            end
        end
        a.vy=0
        a.combo=0
    end
end
local function hatch(a,caught)
    if not caught then
        a.points+=5
        a.escaped+=1
    end
    a.vx,a.vy,a.vz=0,0,0
    a.mana,a.strong=math.max(Sim.cost,a.mana),false
    a.chase=0
    if not caught then a.power=a.original elseif a.cause=="" then a.power=0 end
    a.safe,a.egg,a.energy,a.buffer=2,false,100,0
end
function Sim.returnPoint(a)
    if a.cause~="" and a.id~=0 then
        return a.checkpointX,a.checkpointZ,if a.checkpointX>Sim.coast then -math.pi/2 else 0,a.checkpointY
    end
    return spawnPoint(a.i,a.id,Sim.territory(a) or Sim.zone(a.x,a.z),a.site)
end
local idle=table.freeze({x=0,z=0})
local function move(a,input,preview)
    if a.defeat>0 then
        if preview then return end
        a.defeat-=1
        if a.defeat==Sim.revealSteps then
            local x,z,yaw,y=Sim.returnPoint(a)
            a.x,a.z,a.yaw=x,z,yaw
            a.y,a.ground=y or 0,true
            a.px,a.py,a.pz=a.x,a.y,a.z
        elseif a.defeat==0 then
            hatch(a,true)
            a.captor,a.captorId,a.cause=0,0,""
            track(a)
        end
        return
    end
    if a.offer>0 and not a.egg then
        -- Signed capture serial: positive equips, negative keeps. A later egg invalidates both.
        if input.accept==-a.reward then a.offer,a.queued=0,false
        elseif input.accept==a.reward then a.queued=true end
        if a.queued and not a.meteor and a.boost==0 and a.recovery==0 then
            equip(a,a.offer)
            a.queued=false
        end
    end
    if a.chainTime<=0 then a.combo=0 end
    a.px,a.py,a.pz=a.x,a.y,a.z
    for _,key in {'heat','chainTime','safe','grace','nextBeat','recovery','boost','hop','buffer','bump','lockout','chase','spring','knock','lastPush'} do
        a[key]=math.max(0,a[key]-dt)
    end
    if a.wet>0 and a.lastPush>0 then a.lastPush=math.max(a.lastPush,.08) end
    if a.lastPush==0 then a.pusher,a.pusherId=0,0 end
    if a.guard>0 then a.guard-=1 end
    if a.stun>0 then
        if input.tap and Sim.canShake(a) then
            local cut=math.min(10,a.shake)
            a.shake-=cut
            a.stun=math.max(1,a.stun-cut)
            a.guard=a.stun-1+36
        end
        a.stun-=1
        if a.stun==0 then a.shake=0 end
        input=idle
    end
    local norm=math.max(1,length(input.x,input.z))
    local x,z=input.x/norm,input.z/norm
    if a.wet>0 then
        a.wet-=1
        local surface=if routes.land(a.x,a.z,0) then 0 else routes.sea
        if input.tap then
            a.wet,a.y,a.vx,a.vz,a.vy,a.hop=0,surface+.15,x*13,z*13,16,.25
            a.spring,a.beat,a.lastPush=.2,a.beat+1,0
        elseif a.wet==0 then fall(a,"water")
        else a.y=surface-(1-a.wet/90)*(if a.egg then 1.7 else 2.8) end
        return
    end
    if not input.dive then a.releaseDive=false end
    if input.tap then a.buffer=if a.egg then .145 else .24 end
    if a.egg then
        a.age+=dt
        if a.ground and a.buffer>0 and a.hop==0 then
            a.vx,a.vz,a.vy=x*5.5,z*5.5,5.55
            a.hop,a.buffer=.34,0
        end
        a.vy-=21*dt
        integrate(a)
        if a.ground then a.vx,a.vz=0,0 end
        if a.defeat==0 and a.age>=5.5 and not preview then hatch(a,false);track(a) end
        return
    end
    if length(x,z)>.1 and a.boost==0 then a.yaw=math.atan2(-x,-z) end
    a.pulse=false
    if input.use and not Sim.protected(a) and not input.build and not Sim.canBuild(a) and a.recovery==0 and a.boost==0 and not a.meteor and a.mana>=Sim.cost
        and not (a.power==2 and a.ground) then
        a.strong,a.primed=a.primed,false
        a.mana-=Sim.cost
        a.casts+=1
        a.pulse=a.power==0 or a.power==1
        a.recovery=.18
        if a.power==2 then a.meteor=true
        elseif a.power==3 then a.boost=if a.strong then .37 else .27
        elseif a.power==1 then
            a.windY=a.y
            a.boost=if a.strong then .62 else .5
        else a.boost=if a.strong then .28 else .18 end
    end
    local speed=if a.id==0 then (if input.run then 11.5 else 8) elseif a.ground then (if input.run then motion.run else motion.walk) else motion.air
    local steering=length(x,z)>.1
    local rate=if a.ground then 11 elseif steering then 5 else 2.1
    if a.id~=0 then
        rate=if a.ground then motion.groundRate elseif steering then motion.turn else motion.brake
    end
    if a.grace>.15 or a.bump>1.1 then rate=math.min(rate,3.2) end
    if a.knock>0 then rate=math.min(rate,1.55) end
    a.vx=damp(a.vx,x*speed,rate)
    a.vz=damp(a.vz,z*speed,rate)
    local thin=math.max(0,(a.y-15)/15)
    local cost=1+.27*thin^2+.16*thin^3
    a.dive=a.meteor or (not a.ground and a.grace<=.15 and a.spring==0 and not a.releaseDive and input.dive==true and a.boost==0)
    if a.boost>0 and a.power==3 then
        local rush=if a.strong then 68 else 52
        a.vx,a.vz,a.vy=-math.sin(a.yaw)*rush,-math.cos(a.yaw)*rush,0
    elseif a.boost>0 and a.power==0 then
        local gust=if a.strong then 36 else 24
        a.vx,a.vz,a.vy=-math.sin(a.yaw)*gust,-math.cos(a.yaw)*gust,if a.strong then 20 else 12
    elseif a.boost>0 then
        a.pulse=a.boost>(if a.strong then .22 else .10)
        a.vy=if a.strong then 42 else 33
    elseif a.meteor then a.vy=if a.strong then -86 else -72
    elseif a.dive then a.vy=Sim.diveVelocity(a.vy)
    elseif a.energy>0 and a.nextBeat==0 and (a.buffer>0 or input.hold) then
        a.vy=math.min(18,math.max(0,a.vy)+motion.flap)
        a.energy=math.max(0,a.energy-3.45*cost)
        a.nextBeat=if a.buffer>0 then motion.tap else motion.hold
        a.buffer=0
        a.beat+=1
    else
        if a.vy>0 then a.vy=damp(a.vy,-8,1.55)
        elseif a.vy< -motion.terminal then a.vy=damp(a.vy,-motion.terminal,8)
        else a.vy=math.max(-motion.terminal,a.vy-motion.gravity*dt) end
        a.energy=math.max(0,a.energy-dt*3*(cost-1))
    end
    if not a.ground and routes.wind(a.x,a.z) then
        a.energy=math.max(0,a.energy-25*dt)
        a.vy-=dt*(if a.energy>0 then 8 else 38)
    end
    integrate(a)
    if a.ground then
        a.energy=math.min(100,a.energy+dt*(if input.run then 32 else 85))
        if a.meteor then a.pulse=true end
        a.meteor,a.dive=false,false
    end
end
function Sim.preview(rider:Rider,input:Input)
    move(rider,input,true)
end
function Sim.contact(top:Rider,low:Rider):string
    local gap=top.y-low.y
    if gap>reach.height or Sim.floor(top.x,top.y,top.z)>low.y+.01 then return 'none' end
    local before=top.py-low.py
    local dx,dz=top.x-low.x,top.z-low.z
    if before>=reach.height and before>gap and top.vy<=-3 and not top.ground then
        local t=(before-reach.height)/(before-gap)
        local d=length((top.px-low.px)*(1-t)+dx*t,(top.pz-low.pz)*(1-t)+dz*t)
        if d<=(if top.dive then reach.dive else reach.normal) then return 'stomp' end
        if d<=reach.edge then return 'skim' end
    end
    return if length(dx,dz)<=reach.edge then 'bounce' else 'none'
end
local function shove(b,vx,vz,vy)
    b.vx,b.vz,b.vy,b.ground,b.grace=vx,vz,vy,false,.28
    b.boost,b.meteor,b.dive=0,false,false
end

local function connect(a,b,nx,nz,vy)
    local speed=(if a.strong then goldForce else force)[a.power]
    shove(b,nx*speed,nz*speed,vy)
    b.knock,b.grace=.21,0
    dizzy(b,durations[a.power]+(if a.strong then 12 else 0))
    -- One persistent confirmation per victim, even when a snapshot skips the hit.
    b.pusher,b.pusherId,b.lastPush=a.i,a.id,2
    a.strike+=1
end
function Sim.dashRebound(a)
    shove(a,-math.sin(a.yaw)*16,-math.cos(a.yaw)*16,16)
    a.spring,a.releaseDive=.2,true
end
local function ram(a,b)
    if b.guard>0 or a.power~=3 or a.boost<=0 or math.abs(a.y-b.y)>2 then return false end
    local nx,nz=-math.sin(a.yaw),-math.cos(a.yaw)
    if (b.x-a.x)*nx+(b.z-a.z)*nz<0 then return false end
    connect(a,b,nx,nz,5)
    Sim.dashRebound(a)
    return true
end

local function duel(a,b)
    if not Sim.opponents(a,b) or a.safe+b.safe+a.grace+b.grace>0 or a.egg or b.egg then return end
    if a.y<b.y then a,b=b,a end
    local result=Sim.contact(a,b)
    if result=='none' then return end
    if a.stun>0 then return end
    if result=='skim' then
        a.spring,a.releaseDive=.2,a.dive
        a.vy,a.meteor,a.dive,a.boost=10,false,false,0
        a.skim+=1
        if b.guard==0 then dizzy(b,21) end
        return
    end
    if result=='bounce' then
        if a.spring>0 or b.spring>0 or b.stun>0 then return end
        if a.pulse or b.pulse then return end
        if a.boost==0 or b.boost==0 then
            if ram(a,b) or ram(b,a) then return end
        else
            a.boost,b.boost=0,0
        end
        local theta=math.atan2(a.x-b.x,a.z-b.z)
        local nx,nz=math.sin(theta),math.cos(theta)
        local va,vb=a.vx*nx+a.vz*nz,b.vx*nx+b.vz*nz
        local closing=math.max(0,vb-va)
        local speed=math.clamp(4+.38*closing,4,16)
        -- Retain tangential movement on a glancing hit.
        local da,db=math.max(0,speed-va),math.max(0,speed+vb)
        a.vx,a.vz=a.vx+nx*da,a.vz+nz*da
        b.vx,b.vz=b.vx-nx*db,b.vz-nz*db
        a.grace,b.grace=.25,.25
        return
    end
    Sim.chain(a,false)
    a.kills+=1
    if a.meteor then a.pulse=true;a.strike+=1 end
    a.spring,a.releaseDive=.2,a.dive
    a.vy,a.meteor,a.dive,a.boost=15,false,false,0
    b.stun,b.guard,b.shake,b.knock=0,0,0,0
    a.energy=math.min(100,a.energy+24)
    b.egg,b.age,b.ground,b.dive=true,0,false,false
    a.chase,b.chase=5,0
    b.hit+=1
    b.pulse,b.strong=false,false
    b.buffer,b.recovery,b.boost,b.meteor,b.combo=0,0,0,false,0
    b.original=b.power
    if b.power==0 then b.power=(b.i-1)%3+1 end
    local angle=a.yaw+math.pi
    b.lastPush=0
    b.vx,b.vy,b.vz=21*math.sin(angle),11.5,21*math.cos(angle)
end
function Sim.step(list:{Rider},inputs:{[number]:Input},tick:number,world:any?,bot:any?)
    for _,a in list do
        if not Sim.active(a) then continue end
        local input=inputs[a.id]
        if a.defeat==0 then
            input=input or bot(a,list,tick,world)
            move(a,input,false)
            if a.defeat>0 then
                if a.lastPush>0 then
                    for _,other in list do
                        if other.i==a.pusher and other.id==a.pusherId then other.points+=3;break end
                    end
                end
                a.lastPush,a.pusher,a.pusherId=0,0,0
            end
            if a.id~=0 then restAtHome(a,input) end
        else
            move(a,nil,false)
        end
        if input then input.tap,input.use,input.accept=false,false,nil end
    end
    for i,a in list do
        for j=i+1,#list do duel(a,list[j]) end
    end
    for _,a in list do
        if a.egg or a.defeat>0 or not a.pulse or a.safe>0 or a.grace>0 then continue end
        local fire,twist=a.power==2,a.power==1
        local radius=Sim.powerRange(a.power,a.strong)
        local baseY=if twist then math.min(a.windY,a.y) else a.y
        for _,b in list do
            local dx,dz=b.x-a.x,b.z-a.z
            local d=length(dx,dz)
            if a==b or not Sim.opponents(a,b) or b.egg or b.guard>0 or b.safe+b.grace>0 or d>radius or b.y<baseY-4 or b.y>a.y+4 then continue end
            if Sim.floor(a.x,a.y,a.z)>b.y+.1 or Sim.floor(b.x,b.y,b.z)>a.y+.1 then continue end
            if d<.01 then dx,dz,d=-math.sin(a.yaw),-math.cos(a.yaw),1 end
            connect(a,b,dx/d,dz/d,if twist then -7 elseif fire then 11 else 5)
        end
    end
    if world then world:step(list,tick) end
    for _,b in list do
        if not b.egg or b.age<1.5 or b.age>=5 then continue end
        for _,a in list do
            if not a.egg and a.stun==0 and Sim.opponents(a,b) and (a.boost==0 or a.power==3) and not a.meteor and math.abs(a.y-b.y)<2 and length(a.x-b.x,a.z-b.z)<1.93 then
                a.boost=0
                collect(a,b.power)
                a.points+=5
                a.chase=0
                b.offer,b.queued=0,false
                b.egg,b.defeat,b.captor,b.captorId=false,Sim.defeatSteps,a.i,a.id
                b.vx,b.vy,b.vz,b.buffer,b.hop,b.bump=0,0,0,0,0,0
                break
            end
        end
    end
end
return Sim
