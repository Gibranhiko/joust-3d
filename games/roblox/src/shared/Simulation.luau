--!nonstrict
-- Coordinates are island units, time in seconds. The server owns every contact.
local Sim = {}
local dt = 1/60
Sim.dt = dt
Sim.radius = 110
Sim.normalCost,Sim.fullCost=15,35
Sim.pads = {
    {x=-17,z=2,y=8,r=8},
    {x=15,z=-6,y=12,r=8.5},
    {x=-5,z=-23,y=17,r=7},
    {x=-44,z=-17,y=10,r=10},{x=-68,z=2,y=16,r=9},{x=-52,z=29,y=8,r=11},
    {x=38,z=-36,y=8,r=10},{x=64,z=-11,y=15,r=10},{x=52,z=28,y=11,r=9},
    {x=18,z=51,y=8,r=10},{x=-12,z=73,y=15,r=10},{x=8,z=-75,y=18,r=12},
}
local function length(x,z)
    return math.sqrt(x*x+z*z)
end
local function damp(a,b,rate)
    return a+(b-a)*(1-math.exp(-rate*dt))
end
function Sim.floor(x:number,y:number,z:number):number
    local h=0
    for _,p in Sim.pads do
        if p.y<=y+.01 and length(x-p.x,z-p.z)<p.r then h=math.max(h,p.y) end
    end
    return h
end
-- Leave clear sky for takeoff, including after egg capture.
local function spawnPoint(i)
    local x=({0,21,0,-21})[i]
    local z=({17,8,-13,13})[i]
    return x,z,math.atan2(x,z)
end
function Sim.new(i:number,id:number?)
    local x,z,theta=spawnPoint(i)
    return {
        i=i,ack=0,id=id or 0,x=x,y=0,z=z,
        px=0,py=0,pz=0,vx=0,vy=0,vz=0,yaw=theta,energy=100,ground=true,dive=false,
        points=0,kills=0,combo=0,egg=false,age=0,safe=2,grace=0,
        nextBeat=0,beat=0,buffer=0,hop=0,hit=0,reward=0,escaped=0,
        power=0,mana=100,charge=0,strong=false,boost=0,meteor=false,
        recovery=0,casts=0,loot=0,prize=0,bugs=0,pulse=false,
    }
end
export type Rider=typeof(Sim.new(1,0))
export type Input={x:number,z:number,tap:boolean?,hold:boolean?,run:boolean?,dive:boolean?,use:boolean?,charging:boolean?}
local function ai(a:Rider,list:{Rider},tick:number,world):Input
    local cost,b=math.huge,nil
    for _,other in list do
        if other~=a and other.safe<=0 then
            local d=length(other.x-a.x,other.z-a.z)+.3*math.abs(other.y-a.y)
            if d<cost then cost,b=d,other end
        end
    end
    if world and not a.egg and not (b and b.egg and cost<18) then
        local target=world:target(a,tick)
        if target then
            local dx,dz=target.x-a.x,target.z-a.z
            local d=math.max(1,length(dx,dz))
            return {x=dx/d,z=dz/d,run=true,tap=a.y<target.y-2 and tick%31==0,
                dive=d<5 and a.y>target.y+2,use=false}
        end
    end
    if not b then return {x=0,z=0} end
    local dx,dz=b.x-a.x,b.z-a.z
    local dist=length(dx,dz)
    local factor=(a.egg and -1 or 1)/math.max(1,dist)
    local gap=a.y-b.y
    local attack=not b.egg and dist<4 and gap>2.6
    local tap=(tick+a.i*17)%(41+a.i*3)==0
    return {x=dx*factor,z=dz*factor,tap=tap and (a.egg or (not b.egg and gap<3 and a.y<24)),
        dive=attack,use=(tick+a.i*23)%95==0 and not b.egg and (if a.power==2 then attack else dist>10)}
end
local function integrate(a)
    local old=a.y
    a.x+=a.vx*dt
    a.z+=a.vz*dt
    a.y+=a.vy*dt
    local ht=if a.egg then 2.2 else 3.4
    for _,p in Sim.pads do
        local dx,dz=a.x-p.x,a.z-p.z
        local d=length(dx,dz)
        if old<p.y-.01 and a.y+ht>p.y-2.4 and d<p.r+.55 then
            if old+ht<=p.y-2.399 and a.vy>0 then
                a.y=p.y-2.4-ht
                a.vy=-1.8
            else
                local nx,nz=dx/math.max(d,.001),dz/math.max(d,.001)
                local inward=math.min(0,nx*a.vx+nz*a.vz)
                a.x=p.x+nx*(p.r+.55)
                a.z=p.z+nz*(p.r+.55)
                a.vx-=nx*inward
                a.vz-=nz*inward
            end
        end
    end
    local scale=math.max(1,length(a.x,a.z)/(Sim.radius-1.5))
    a.x/=scale
    a.z/=scale
    local floor=Sim.floor(a.x,old,a.z)
    a.ground=a.y<=floor and a.vy<=0
    if a.ground then
        a.y=floor
        a.vy=0
        a.combo=0
    end
end
local function hatch(a,caught)
    if caught then
        a.x,a.z,a.yaw=spawnPoint(a.i)
        a.y=0
    else
        a.points+=5
        a.escaped+=1
    end
    a.vx,a.vy,a.vz=0,0,0
    a.charge,a.mana,a.strong=0,math.max(35,a.mana),false
    a.safe,a.egg,a.power,a.energy,a.buffer=2,false,0,100,0
end
local function move(a,input,preview)
    a.px,a.py,a.pz=a.x,a.y,a.z
    for _,key in {'safe','grace','nextBeat','recovery','boost','hop','buffer'} do
        a[key]=math.max(0,a[key]-dt)
    end
    local norm=math.max(1,length(input.x,input.z))
    local x,z=input.x/norm,input.z/norm
    if input.tap then a.buffer=.145 end
    if a.egg then
        a.age+=dt
        if a.ground and a.buffer>0 and a.hop==0 then
            a.vx,a.vz,a.vy=x*5.5,z*5.5,5.55
            a.hop,a.buffer=.34,0
        end
        a.vy-=21*dt
        integrate(a)
        if a.ground then a.vx,a.vz=0,0 end
        if a.age>=5.5 and not preview then hatch(a,false) end
        return
    end
    if length(x,z)>.1 and a.boost==0 then a.yaw=math.atan2(-x,-z) end
    a.pulse=false
    if a.mana<Sim.normalCost then a.mana=math.min(Sim.normalCost,a.mana+dt*3) end
    if input.charging and not input.use and a.mana>=Sim.fullCost then
        a.charge=math.min(1,a.charge+dt)
    else
        if input.use and a.recovery==0 and a.boost==0 and not a.meteor and a.mana>=Sim.normalCost
            and not (a.power==2 and a.ground) then
            a.strong=a.charge>=1 and a.mana>=Sim.fullCost
            a.mana-=if a.strong then Sim.fullCost else Sim.normalCost
            a.casts+=1
            a.recovery=.18
            if a.power==2 then a.meteor=true
            elseif a.power==3 then a.boost=if a.strong then .37 else .27
            elseif a.power==1 then a.boost=if a.strong then .62 else .5
            else a.boost=if a.strong then .28 else .18 end
            a.pulse=a.strong and a.power~=2
        end
        a.charge=0
    end
    local speed=if a.id==0 then 8 elseif a.ground then (if input.run then 13 else 5) else 15
    local steering=length(x,z)>.1
    local rate=if a.ground then 11 elseif steering then 5 else 2.1
    if a.id~=0 then
        rate=if a.ground then 18 elseif steering then 12 else 5
    end
    a.vx=damp(a.vx,x*speed,rate)
    a.vz=damp(a.vz,z*speed,rate)
    local thin=math.max(0,(a.y-15)/15)
    local cost=1+.27*thin^2+.16*thin^3
    a.dive=a.meteor or (not a.ground and input.dive==true and a.boost==0)
    if a.boost>0 and a.power==3 then
        local rush=if a.strong then 68 else 52
        a.vx,a.vz,a.vy=-math.sin(a.yaw)*rush,-math.cos(a.yaw)*rush,0
    elseif a.boost>0 and a.power==0 then
        local gust=if a.strong then 36 else 24
        a.vx,a.vz,a.vy=-math.sin(a.yaw)*gust,-math.cos(a.yaw)*gust,if a.strong then 20 else 12
    elseif a.boost>0 then a.vy=if a.strong then 42 else 33
    elseif a.meteor then a.vy=if a.strong then -65 else -49
    elseif a.dive then a.vy=damp(a.vy,-34,6)
    elseif a.energy>0 and a.nextBeat==0 and (a.buffer>0 or input.hold) then
        a.vy=math.min(18,math.max(0,a.vy)+9.4)
        a.energy=math.max(0,a.energy-3.45*cost)
        a.nextBeat=if a.buffer>0 then .195 else .33
        a.buffer=0
        a.beat+=1
    else
        a.vy=damp(a.vy,-8,if a.vy>0 then 1.55 else 2.6)
        a.energy=math.max(0,a.energy-dt*3*(cost-1))
    end
    integrate(a)
    if a.ground then
        a.energy=math.min(100,a.energy+dt*(if input.run then 32 else 85))
        if a.meteor and a.strong then a.pulse=true end
        a.meteor,a.dive=false,false
    end
end
function Sim.preview(rider:Rider,input:Input)
    move(rider,input,true)
end
function Sim.contact(top:Rider,low:Rider):string
    local gap=top.y-low.y
    if gap>2.55 or Sim.floor(top.x,top.y,top.z)>low.y+.01 then return 'none' end
    local before=top.py-low.py
    local dx,dz=top.x-low.x,top.z-low.z
    if before>=2.55 and before>gap and top.vy<=-3 and not top.ground then
        local t=(before-2.55)/(before-gap)
        local d=length((top.px-low.px)*(1-t)+dx*t,(top.pz-low.pz)*(1-t)+dz*t)
        if d<=(if top.dive then 1.85 else 1.45) then return 'stomp' end
    end
    return if length(dx,dz)<=2.2 then 'bounce' else 'none'
end
local function duel(a,b)
    if a.safe+b.safe+a.grace+b.grace>0 or a.egg or b.egg then return end
    if a.y<b.y then a,b=b,a end
    local result=Sim.contact(a,b)
    if result=='none' then return end
    if result=='bounce' then
        local theta=math.atan2(a.x-b.x,a.z-b.z)
        a.vx,a.vz=11*math.sin(theta),11*math.cos(theta)
        b.vx,b.vz=-a.vx,-a.vz
        a.grace,b.grace=.25,.25
        return
    end
    a.combo+=1
    a.kills+=1
    a.points+=math.min(30,10+5*(a.combo-1))
    if a.meteor and a.strong then a.pulse=true end
    a.vy,a.meteor,a.dive=13,false,false
    a.energy=math.min(100,a.energy+24)
    b.egg,b.age,b.ground,b.dive=true,0,false,false
    b.hit+=1
    b.charge,b.pulse,b.strong=0,false,false
    b.buffer,b.recovery,b.boost,b.meteor,b.combo=0,0,0,false,0
    if b.power==0 then b.power=(b.i-1)%3+1 end
    local angle=if length(b.x,b.z)>Sim.radius-18 then math.atan2(-b.x,-b.z) else a.yaw+math.pi
    b.vx,b.vy,b.vz=21*math.sin(angle),11.5,21*math.cos(angle)
end
function Sim.step(list:{Rider},inputs:{[number]:Input},tick:number,world:any?)
    for _,a in list do
        local input=inputs[a.id] or ai(a,list,tick,world)
        move(a,input,false)
        input.tap,input.use=false,false
    end
    for i,a in list do
        for j=i+1,#list do duel(a,list[j]) end
    end
    for _,a in list do
        if a.egg or not a.strong or not (a.pulse or (a.power==3 and a.boost>0)) then continue end
        local radius=({[0]=5,10,12,3.4})[a.power]
        for _,b in list do
            local dx,dz=b.x-a.x,b.z-a.z
            local d=length(dx,dz)
            if a==b or b.egg or b.safe+b.grace>0 or d>radius or math.abs(a.y-b.y)>4 then continue end
            if Sim.floor(a.x,a.y,a.z)>b.y+.1 or Sim.floor(b.x,b.y,b.z)>a.y+.1 then continue end
            local k=38/math.max(.1,d)
            b.vx,b.vz,b.vy,b.grace=dx*k,dz*k,11,.28
        end
    end
    if world then world:step(list,tick) end
    for _,b in list do
        if not b.egg or b.age<1.5 or b.age>=5 then continue end
        for _,a in list do
            if not a.egg and a.boost==0 and not a.meteor and math.abs(a.y-b.y)<2 and length(a.x-b.x,a.z-b.z)<1.93 then
                a.power,a.charge,a.strong=b.power,0,false
                a.mana=math.min(100,a.mana+30)
                a.points+=5
                a.reward+=1
                hatch(b,true)
                break
            end
        end
    end
end
return Sim
