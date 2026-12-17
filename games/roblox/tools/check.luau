-- Run locally with the standalone Luau CLI.
local Sim=require('../src/shared/Simulation')
local function verdict(d,dive)
    local a,b=Sim.new(1,1),Sim.new(2,2)
    a.py,a.y,b.py,b.y=2.55,2,0,0
    a.vy,a.ground,a.dive=-3,false,dive
    a.x,a.px,b.x,b.px=d,d,0,0
    a.z,a.pz,b.z,b.pz=0,0,0,0
    return Sim.contact(a,b)
end
assert(verdict(0,false)=='stomp' and verdict(1.45,false)=='stomp')
assert(verdict(1.85,false)=='bounce' and verdict(1.85,true)=='stomp')
local a,b=Sim.new(1,1),Sim.new(2,2)
a.x,a.y,a.z,a.vy,a.ground,a.safe=0,2.6,0,-12,false,0
b.x,b.z,b.safe=0,0,0
local controls={{x=0,z=0},{x=0,z=0}}
Sim.step({a,b},controls,1)
assert(b.egg and a.kills==1 and a.points==10)
for i=2,82 do Sim.step({a,b},controls,i) end
assert(b.egg and math.abs(b.z)>15)
a.x,a.y,a.z,a.vx,a.vy,a.vz=b.x,b.y,b.z,b.vx,b.vy,b.vz
b.age=1.6
Sim.step({a,b},controls,83)
assert(a.power==2 and a.points==15 and not b.egg)
local f=Sim.new(1,1)
for i=1,180 do controls[1].hold=true;Sim.step({f},controls,i) end
assert(f.y>12 and f.energy<100)
local list={Sim.new(1),Sim.new(2),Sim.new(3),Sim.new(4)}
for i=1,7200 do Sim.step(list,{},i) end
local count=0
for _,r in list do
    assert(r.y>=0 and r.y<200 and r.energy>=0 and r.energy<=100)
    count+=r.kills
end
print("contacts, egg flight, capture, powers, flight OK. Bot kills in 120s:",count)

-- An equipped power remains usable after the initial wingbeat.
for id=1,3 do
    local rider=Sim.new(1,1)
    rider.power=id
    rider.y,rider.ground=10,false
    local input={x=1,z=0,use=false}
    for tick=1,12 do Sim.step({rider},{input},tick) end
    input.use=true
    Sim.step({rider},{input},13)
    assert(rider.cooldown>0)
    if id==1 then assert(rider.vy==33)
    elseif id==2 then assert(rider.meteor and rider.vy==-49)
    else assert(rider.vx>51) end
    local previous=rider.cooldown
    input.use=true
    Sim.step({rider},{input},14)
    assert(rider.cooldown<previous)
end

local top,low=Sim.new(1,1),Sim.new(2,2)
top.x,top.px,top.y,top.py,top.z,top.pz=-17,-17,8,8.7,2,2
low.x,low.px,low.y,low.py,low.z,low.pz=-17,-17,5.9,5.9,2,2
top.ground,top.vy=false,-10
assert(Sim.contact(top,low)=='none')
local escape=Sim.new(1,1)
escape.egg=true
for i=1,338 do Sim.step({escape},{{x=0,z=0,tap=i==1}},i) end
assert(not escape.egg and escape.escaped==1 and escape.safe>0)
print("tornado, meteor, dash, cooldown, platform and escape OK")

for i=1,4 do
    local player=Sim.new(i,-i)
    local input={[-i]={x=0,z=0,hold=true}}
    for t=1,180 do Sim.step({player},input,t) end
    assert(player.y>18, "Blocked takeoff in slot "..i)
    input[-i].hold=false
    input[-i].dive=true
    for t=181,360 do Sim.step({player},input,t) end
    assert(player.ground and player.y==0 and not player.dive)
end
print("Takeoff and dive in all four slots OK")

local hunter,egg=Sim.new(1,-1),Sim.new(2,-2)
egg.egg=true
egg.x,egg.z=hunter.x,hunter.z
local pair={[-1]={x=0,z=0},[-2]={x=0,z=0}}
for t=1,89 do Sim.step({hunter,egg},pair,t) end
assert(egg.egg and hunter.reward==0)
for t=90,92 do Sim.step({hunter,egg},pair,t) end
assert(not egg.egg and hunter.reward==1)

local flyer=Sim.new(1,-1)
local held={[-1]={x=0,z=0,hold=true}}
for t=1,900 do
    Sim.step({flyer},held,t)
    if flyer.energy==0 then break end
end
assert(flyer.energy==0 and flyer.y>15)
held[-1].hold=false
held[-1].dive=true
for t=1,300 do Sim.step({flyer},held,t) end
assert(flyer.ground and flyer.energy==100)
print("Egg protection, exhaustion and recovery OK")

local Prediction=require("../src/client/Prediction")
local predict=Prediction.new(Sim)
local server=Sim.new(1,1)
local idle={x=0,z=0}
local tap={x=0,z=0,tap=true}
local first,seq=predict(server,tap,Sim.dt)
assert(first.y>0 and first.beat==1 and server.beat==0)
local stale=table.clone(server)
local nextView=predict(stale,idle,Sim.dt)
assert(nextView.beat==1 and nextView.y>first.y)
local confirmed=table.clone(server)
Sim.step({confirmed},{tap},1)
confirmed.ack=seq
local view=predict(confirmed,idle,Sim.dt)
assert(view.beat==1 and view.y>nextView.y)
local hit=table.clone(confirmed)
hit.egg,hit.hit,hit.age=true,1,5.49
view=predict(hit,idle,Sim.dt)
assert(view.egg and view.escaped==0 and view.points==0)
local recovered=Sim.new(1,1)
view=predict(recovered,idle,Sim.dt)
assert(view.ground and view.y==0 and not view.egg)
local fly=Sim.new(1,1)
fly.y,fly.ground=20,false
local right={x=1,z=0}
for t=1,12 do Sim.step({fly},{right},t) end
assert(fly.vx>=13.5 and fly.vx<=15)
for t=1,4 do Sim.step({fly},{{x=-1,z=0}},t) end
assert(fly.vx<0)
print("Local preview, replay, egg authority, 200 ms flight and reversal OK")

-- Even at five frames per second an old snapshot must not erase a pending tap.
local delayed=Prediction.new(Sim)
local initial=Sim.new(1,1)
for frame=1,5 do
    local shown=delayed(table.clone(initial),{x=0,z=0,tap=frame==1},.2)
    assert(shown.beat==1 and initial.beat==0)
end

-- Play retains an edge until the next available step, including above 60 FPS.
for _,fps in {30,60,120,144,240} do
    local advance=Prediction.new(Sim)
    local snapshot=Sim.new(1,1)
    local steps=0
    for frame=1,fps do
        local shown,sequence,stepped=advance(snapshot,{x=0,z=0,tap=true,use=true},1/fps)
        assert(stepped==(sequence>steps))
        assert(sequence<=math.ceil(frame*60/fps))
        if frame==1 then assert(shown.beat==1) end
        steps=sequence
    end
    assert(steps==60 and snapshot.beat==0)
    local _,sequence=advance(snapshot,idle,Sim.dt)
    assert(sequence==61)
end
print("Burst prediction stays at 60 steps/s across 30-240 FPS")
