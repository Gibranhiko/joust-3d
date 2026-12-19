-- Run locally with the standalone Luau CLI.
local Sim=require('../src/shared/Simulation')
do
    local layout=require("../src/client/MenuLayout")
    for _,size in {{320,568},{390,780},{568,250},{640,300},{844,330},{1024,720},{1366,960},{1920,1080}} do
        for page,count in {home=4,nest=4,help=6,settings=6} do
            local w,h=size[1],size[2]
            local m=layout(w,h,page,count)
            assert(m.x>=0 and m.x+360*m.scale<=w and m.y>=0 and m.y+m.total*m.scale<=h)
            assert(m.top>=32 and (m.step-4)*m.scale>=30,page)
        end
    end
    print("32 menu layouts within viewport OK")
end
Sim.configure(require("../src/shared/Routes"))
do
    local Tap=require("../src/client/TapDive")
    for _,short in {290,375,768,1024} do
        assert(Tap.quick(.12,Tap.dragged(4,3,short)))
        assert(not Tap.quick(.25,false) and not Tap.quick(.1,Tap.dragged(17,0,short)))
        assert(Tap.radius(short)>=26 and Tap.radius(short)<=43)
    end
    local pilot=Sim.new(1,11)
    assert(not Tap.ready(pilot))
    pilot.ground=false
    assert(Tap.ready(pilot))
    for k,v in {egg=true,defeat=1,stun=8,wet=1,spring=.2,meteor=true,boost=.1,releaseDive=true} do
        local old=pilot[k]
        pilot[k]=v
        assert(not Tap.ready(pilot),k)
        pilot[k]=old
    end
    assert(Tap.blocked(Sim,-17,12,2,-17,1,2))
    assert(Tap.blocked(Sim,475,6,22,483,5,22))
    assert(Tap.blocked(Sim,-37,5,-18,-37,1,-18))
    assert(not Tap.blocked(Sim,1,10,174,3,1,171))
    print("Touch gesture thresholds, blocked paths and dive states OK")
end
do
    local guide=require("../src/client/Guide")(Sim,{}, {point=true}, {learned=0})
    local a=Sim.new(1,11)
    a.x,a.z,a.ground=0,15,false
    assert(not guide(a,false,true,false,true))
    a.offer=2
    assert(not guide(a,false,false,false,true))
    a.offer=0
    local prompt=guide(a,false,false,false,true)
    assert(prompt and string.find(prompt,"Toca al objetivo",1,true))
    a.dive=true
    assert(guide(a,false,false,false,true)~=prompt)
    print("Contextual dive hint and power choice priority OK")
end
local Bots=require("../src/server/Bots")
local drive=Bots.new(Sim)
local function verdict(d,dive)
    local a,b=Sim.new(1,1),Sim.new(2,2)
    a.py,a.y,b.py,b.y=2.55,2,0,0
    a.vy,a.ground,a.dive=-3,false,dive
    a.x,a.px,b.x,b.px=d,d,0,0
    a.z,a.pz,b.z,b.pz=0,0,0,0
    return Sim.contact(a,b)
end
assert(verdict(0,false)=='stomp' and verdict(1.45,false)=='stomp')
assert(verdict(1.70,false)=='stomp' and verdict(1.85,false)=='skim')
assert(verdict(2.10,true)=='stomp' and verdict(2.2,true)=='skim' and verdict(2.21,true)=='none')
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
assert(b.defeat==Sim.defeatSteps and b.captor==a.i and b.captorId==a.id)
local lastX,lastZ=b.x,b.z
local used=b.casts
local beforeEscape=b.escaped
local action={x=1,z=0,tap=true,hold=true,use=true,dive=true}
local independent=Sim.new(3,3)
local loopInputs={controls[1],action,{x=1,z=0,run=true}}
local startX=independent.x
local watched=table.clone(b)
for step=1,160 do Sim.preview(watched,action) end
assert(watched.defeat==150 and watched.x==lastX)
for step=1,150 do
    action.tap,action.use=true,true
    Sim.step({a,b,independent},loopInputs,83+step)
    assert(b.defeat==150-step and b.casts==used and not b.egg)
    assert(a.reward==1 and b.escaped==beforeEscape)
    if step<129 then assert(b.x==lastX and b.z==lastZ) end
    if step<150 then assert(not Sim.opponents(a,b) and b.safe==0) end
end
assert(independent.x>startX+5 and b.safe==2 and b.ground and b.energy==100)
assert(Sim.zone(b.x,b.z)==Sim.duel and b.power==0 and b.buffer==0)
print("Single capture, 150-step exclusion, uninterrupted neighbor and protected return OK")
local f=Sim.new(1,1)
for i=1,180 do controls[1].hold=true;Sim.step({f},controls,i) end
assert(f.y>12 and f.energy<100)
local list={Sim.new(1),Sim.new(2),Sim.new(3),Sim.new(4)}
do
    local pack,decode=require("../src/shared/FlightState").new(Sim)
    for i=1,7200 do
        Sim.step(list,{},i,nil,drive)
        if i%3~=0 then continue end
        local copy=decode(pack(list))
        for slot,rider in list do
            for k,v in rider do assert(copy[slot][k]==v,k) end
            for k,v in copy[slot] do assert(rider[k]==v,k) end
        end
    end
end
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
    assert(rider.mana==80)
    if id==1 then assert(rider.vy==33)
    elseif id==2 then assert(rider.meteor and rider.vy==-72)
    else assert(rider.vx>51) end
    local previous=rider.mana
    input.use=true
    Sim.step({rider},{input},14)
    assert(rider.mana==previous)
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
print("tornado, meteor, dash, recovery, platform and escape OK")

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
hunter.x,hunter.z=0,0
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
assert(fly.vx>=.95*Sim.motion.air and fly.vx<=Sim.motion.air)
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
        if frame==1 then assert(shown.casts==1 and shown.mana==80) end
        steps=sequence
    end
    assert(steps==60 and snapshot.beat==0)
    local _,sequence=advance(snapshot,idle,Sim.dt)
    assert(sequence==61)
end
print("Burst prediction stays at 60 steps/s across 30-240 FPS")

local Meadow=require('../src/shared/Meadow')
for power=0,3 do
    local hero=Sim.new(1,1)
    hero.z=120 -- no passive refill away from the nest
    hero.power=power
    hero.primed=true
    local cmd={x=0,z=0}
    for use=1,6 do
        hero.y,hero.ground,cmd.use=9,false,true
        Sim.step({hero},{cmd},use*60)
        assert(hero.strong==(use==1) and not hero.primed)
        for t=1,59 do Sim.step({hero},{cmd},use*60+t) end
        assert(hero.mana==math.max(0,100-use*20) and hero.casts==math.min(5,use))
    end
    for t=361,760 do Sim.step({hero},{cmd},t) end
    assert(hero.mana==0)
end
local meadow=Meadow.new(Sim)
local hero=Sim.new(1,1)
local bug=#meadow.items
while bug>0 and meadow.items[bug].kind~="bug" do bug-=1 end
assert(bug>0)
local function over(id,t,y)
    hero.x,hero.z=Meadow.position(meadow.items[id],id,t)
    hero.y,hero.vy=y,-8
end
hero.mana=0
over(bug,1,0)
Sim.step({hero},{{x=0,z=0}},1,meadow)
assert(hero.bugs==0)
over(bug,2,1)
Sim.step({hero},{{x=0,z=0}},2,meadow)
assert(hero.bugs==1 and hero.vy>0 and hero.mana>=20)
over(bug,3,1)
Sim.step({hero},{{x=0,z=0}},3,meadow)
assert(hero.bugs==1)
meadow:step({},962)
assert(meadow.mask:sub(bug,bug)=="1")
hero.mana,hero.energy=10,10
for i,p in meadow.items do
    if p.kind=="gem" then
        over(i,963,p.y-1.2)
        meadow:step({hero},963)
        assert(hero.mana==100 and hero.energy==100 and hero.prize==2 and hero.primed)
        break
    end
end
local bots={Sim.new(1),Sim.new(2),Sim.new(3),Sim.new(4)}
for t=1,7200 do Sim.step(bots,{},t,meadow,drive) end
local loot,kills=0,0
for _,bot in bots do loot+=bot.loot;kills+=bot.kills end
assert(loot>0 and kills>0)
print("Instant powers, reserve, bug stomp, respawn, gems OK. Bot loot and kills",loot,kills)

-- Two riders contesting the same item cannot both claim it.
local field=Meadow.new(Sim)
local one,two=Sim.new(1,1),Sim.new(2,2)
for _,r in {one,two} do
    r.x,r.z,r.mana=field.items[1].x,field.items[1].z,50
end
field:step({one,two},3)
assert(one.loot+two.loot==1 and one.mana+two.mana==120)
field:step({two,one},6)
assert(one.loot+two.loot==1)
field:step({two,one},723)
assert(one.loot==1 and two.loot==1)
for _,r in {one,two} do
    r.x,r.z=field.position(field.items[bug],bug,724)
    r.px,r.pz,r.py,r.y,r.vy=r.x,r.z,1.1,.88,-12
end
one.bugs=5
field:step({one,two},724)
assert(one.bugs==6 and one.prize==2 and one.primed and one.mana==100 and two.bugs==0)
print("Shared pickups, single stomp and sixth reward OK")

-- Diamond shockwaves move riders inside the radius without awarding a stomp.
local function push(power,range,primed)
    local source,target=Sim.new(1,1),Sim.new(2,2)
    source.x,source.z,source.power,source.primed,source.safe=0,0,power,primed,0
    target.x,target.z,target.safe=range,0,0
    if power==2 then source.y,source.ground=.6,false end
    Sim.step({source,target},{{x=0,z=0,use=true},{x=0,z=0}},1)
    assert(not target.egg and source.kills==0)
    return target.vx>0
end
assert(push(1,8,true) and not push(1,11,true) and not push(1,8,false))
assert(push(0,3,false) and not push(0,6,false) and push(0,6,true))
assert(push(2,5,false))
do
    for _,shell in {false,true} do
        local dash,victim=Sim.new(1,1),Sim.new(2,2)
        dash.x,dash.z,dash.safe,dash.power=0,0,0,3
        victim.x,victim.z,victim.safe,victim.egg,victim.age,victim.power=5,0,0,shell,2,1
        local cmds={{x=1,z=0,use=true},{x=0,z=0}}
        for tick=1,6 do Sim.step({dash,victim},cmds,tick) end
        assert(dash.boost==0 and dash.kills==0)
        if shell then assert(dash.reward==1 and dash.power==3 and dash.offer==1 and victim.defeat>0)
        else assert(dash.vy>0 and victim.vx>10 and victim.stun>0 and not victim.egg) end
    end
end
assert(push(2,11,true) and not push(2,13,true) and not push(2,11,false))
assert(not push(3,3,true) and not push(3,6,true))
local grounded=Sim.new(1,1)
grounded.power,grounded.primed=2,true
Sim.step({grounded},{{x=0,z=0,use=true}},1)
assert(grounded.mana==100 and grounded.casts==0 and grounded.primed)
print("Diamond ranges and grounded Meteor OK")

-- The garden is shared. The boundary applies to attacks in either direction.
local visitor,rival=Sim.new(1,1),Sim.new(2,2)
assert(not Sim.zone(visitor.x,visitor.z))
local visitors={visitor,rival}
local stillInputs={{x=0,z=0},{x=0,z=0}}
for _,z in {118,29.4,28.6} do
    visitor.fight,rival.fight=0,0
    visitor.x,visitor.y,visitor.z,visitor.safe=0,2.6,z,0
    visitor.vy,visitor.ground=-12,false
    rival.x,rival.z,rival.safe=0,if z==118 then z else 58-z,0
    Sim.step(visitors,stillInputs,1)
    assert(not rival.egg and rival.grace==0 and visitor.kills==0)
end
visitor.y,visitor.z,visitor.power,visitor.primed=.6,28.6,2,true
stillInputs[1].use=true
Sim.step(visitors,stillInputs,2)
assert(rival.grace==0)
-- Start together, leave together, capture outside and respawn in the original zone.
do
    local pursuer,shell=Sim.new(1,1),Sim.new(2,2)
    pursuer.x,pursuer.z,pursuer.safe=0,24,0
    shell.x,shell.z,shell.safe=0,28,0
    Sim.step({pursuer,shell},stillInputs,1)
    pursuer.z,shell.z,pursuer.y,pursuer.vy,pursuer.ground=31,31,2.6,-12,false
    pursuer.yaw=math.pi
    Sim.step({pursuer,shell},stillInputs,2)
    assert(shell.egg)
    for t=3,99 do Sim.step({pursuer,shell},stillInputs,t) end
    assert(shell.z>44 and Sim.opponents(pursuer,shell))
    pursuer.x,pursuer.z=shell.x,shell.z
    Sim.step({pursuer,shell},stillInputs,100)
    assert(pursuer.reward==1 and shell.defeat==150)
    local x,z=Sim.returnPoint(shell)
    assert(Sim.zone(x,z)==Sim.duel)
    pursuer.z=28
    Sim.step({pursuer},stillInputs,101)
    pursuer.z=45
    Sim.step({pursuer},stillInputs,102)
    assert(pursuer.fight==0)
    pursuer.z=32
    Sim.step({pursuer},stillInputs,103)
    assert(pursuer.fight==0)
end
do
    local ai=Bots.new(Sim)
    local robot,player=Sim.new(2),Sim.new(1,1)
    local chasePair={player,robot}
    player.x,player.z,player.safe=0,28,0
    robot.x,robot.z,robot.safe=0,24,0
    Sim.step(chasePair,stillInputs,1,nil,ai)
    player.z=40
    for t=2,90 do Sim.step(chasePair,stillInputs,t,nil,ai) end
    assert(robot.z>29)
    player.z=70
    for t=91,230 do Sim.step(chasePair,stillInputs,t,nil,ai) end
    assert(Sim.zone(robot.x,robot.z)==Sim.duel and player.hit==0)
    robot.ground,robot.x,robot.y,robot.z=false,0,0,28
    robot.egg,robot.vx,robot.vz,robot.vy=true,0,21,11.5
    for t=231,260 do Sim.step(chasePair,stillInputs,t,nil,ai) end
    assert(robot.z>35)
    local stuck=Sim.new(2)
    local turn=Bots.new(Sim)
    local start=turn(stuck,{player,stuck},1)
    local finish=turn(stuck,{player,stuck},37)
    assert(start.x*finish.x+start.z*finish.z<0)
end
do
    -- A bot gives a recovering player space, not the next occupant of that slot.
    local decide=Bots.new(Sim)
    local old,robot,new=Sim.new(1,10),Sim.new(2),Sim.new(1,11)
    for _,r in {old,robot,new} do
        r.fight,r.safe,r.x,r.z=1,0,if r==robot then 0 else 9,10
    end
    old.egg,old.hit=true,1
    decide(robot,{old,robot},1)
    old.egg=false
    assert(not decide(robot,{old,robot},7).tap)
    assert(decide(robot,{new,robot},13).tap,"New rider inherited the previous rider's respite")
end
local gate=Sim.new(1,1)
gate.x,gate.z=Sim.portal.x,Sim.portal.z
local gateView=table.clone(gate)
for n=1,36 do
    Sim.preview(gateView,stillInputs[1])
    Sim.step({gate},stillInputs,n)
    if n<36 then assert(gate.warps==0) end
end
assert(Sim.zone(gate.x,gate.z)==Sim.arena and gate.safe>0 and gate.x==gateView.x and gate.z==gateView.z)
local practice={Sim.new(1,1),Sim.new(2),Sim.new(3),Sim.new(4)}
local active=Bots.new(Sim)
local meadow2=Meadow.new(Sim)
for t=1,3600 do
    Sim.step(practice,{stillInputs[1]},t,meadow2,active)
    for i=2,4 do
        local bot=practice[i]
        assert(not Sim.garden(bot.x,bot.z) and bot.warps==0)
    end
end
assert(practice[1].hit==0 and practice[3].kills+practice[4].kills>0)
print("Garden, perimeter, gate prediction and territorial fights OK")

-- Sight regression: at half thickness the camera ray missed the upper rim.
local dz,dy=17*math.cos(.38),17*math.sin(.38)
assert(Sim.crosses(-17,2.25,-17.4,-17,2.25+dy,-17.4+dz,-17,8,2,8,Sim.depth))
assert(Sim.crosses(0,7,-12,0,7,12,0,8,0,8,Sim.depth))
assert(not Sim.crosses(0,9,-12,0,9,12,0,8,0,8,Sim.depth))
local rim=Sim.new(1,1)
rim.x,rim.z,rim.y,rim.vy,rim.ground=-17,2,1.2,12,false
Sim.preview(rim,idle)
assert(rim.vy<0 and rim.y+3.4<=8-Sim.depth+.001)
local rock=Sim.rocks[1]
assert(Sim.floor(rock.x,rock.y,rock.z)==rock.y)

for _,portal in {Sim.portal,Sim.returnGate} do
    for i=1,4 do
        for direction=0,7 do
            local actor=Sim.new(i,i)
            local x,z=math.sin(direction*math.pi/4),math.cos(direction*math.pi/4)
            actor.x,actor.z=portal.x+x*3.41,portal.z+z*3.41
            actor.y,actor.ground=6,false
            local command={x=-x,z=-z}
            local replica=table.clone(actor)
            Sim.preview(replica,command)
            Sim.step({actor},{[i]=command},1)
            assert(actor.warps==0 and replica.gateTime==0)
            actor.x,actor.y,actor.z,actor.ground,actor.vx,actor.vz=portal.x,0,portal.z,true,0,0
            replica=table.clone(actor)
            for n=1,36 do
                Sim.preview(replica,idle)
                Sim.step({actor},{[i]=idle},n)
            end
            assert(actor.warps==1 and actor.safe==2 and actor.x==replica.x and actor.z==replica.z)
            assert((Sim.zone(actor.x,actor.z)==Sim.arena)==(portal==Sim.portal))
            actor.x,actor.z=portal.x,portal.z
            Sim.preview(actor,idle)
            assert(actor.warps==1)
        end
    end
    for _,case in {"high","egg","bot"} do
        local actor=Sim.new(1,if case=="bot" then 0 else 1)
        actor.x,actor.z,actor.egg,actor.y=portal.x,portal.z,case=="egg",if case=="high" then 9 else 0
        Sim.preview(actor,idle)
        assert(actor.warps==0)
    end
end
print("Camera rim, rock, ceiling and intentional portals OK")

local counts={bug=0,gem=0,wing=0}
for i,p in field.items do
    counts[p.kind]+=1
    if p.kind~="bug" then continue end
    local x,z=Meadow.position(p,i,3)
    for _,shellCase in {false,true} do
        local actor=Sim.new(1,1)
        actor.x,actor.z,actor.safe,actor.egg=x,z,0,shellCase
        local w=Meadow.new(Sim)
        w:step({actor},3)
        local energy=if shellCase or Sim.garden(x,z) then 100 else 90
        assert(actor.bump==1.2 and actor.energy==energy and actor.vy>0 and actor.bugs==0)
        w:step({actor},4)
        assert(actor.energy==energy)
    end
end
assert(counts.bug==22 and counts.wing>176 and counts.gem>=14)
print("Garden, bump immunity, eggs and route inventory OK")

-- A power press outside an eligible home must keep its normal meaning.
local resident=Sim.new(1,11)
resident.mana,resident.energy=0,0
local build={x=0,z=0,build=true}
local function atNest(command,frames)
    for t=1,frames do Sim.step({resident},{[11]=command},t) end
end
atNest(idle,45)
assert(resident.mana==100 and resident.energy==100 and not resident.primed)
resident.history,resident.points=90,9
atNest(build,60)
assert(resident.nest==1 and not Sim.canBuild(resident))
resident.points=10
atNest(build,59)
assert(resident.building==59 and resident.casts==0)
atNest(idle,1)
assert(resident.building==0)
atNest(build,60)
assert(resident.nest==2 and resident.points==10 and not Sim.canBuild(resident))
resident.points=410
atNest(build,65)
assert(resident.nest==2)
atNest(idle,1)
atNest(build,25)
resident.x,resident.z=Sim.nests[2].x,Sim.nests[2].z
resident.mana=0
atNest(build,70)
assert(resident.nest==2 and resident.mana==0 and resident.building==0)
resident.x,resident.z=Sim.nests[1].x,Sim.nests[1].z
atNest(idle,1)
atNest(build,60)
assert(resident.nest==3 and resident.points==410 and resident.history==90)
atNest({x=0,z=0,use=true},1)
assert(resident.casts==1 and resident.mana==80)
local Profiles=require("../src/server/Profiles")
local record=Profiles.merge(nil,"one",100,2)
record=Profiles.merge(record,"two",50,1)
record=Profiles.merge(record,"one",100,2)
assert(record.total==150 and record.level==2)
record=Profiles.merge(record,"two",400,3)
assert(record.total==500 and record.level==3)
assert(not pcall(Profiles.merge,{version=2},"old",10,1))
print("Home recovery, thresholds, cancellation, ownership, hold and profile retries OK")

-- Simulate a save that reached storage but lost its reply. A reconnect uses a new slot.
local writes,attempts={},0
local fakeStore={}
function fakeStore:UpdateAsync(key,update)
    writes[key]=update(writes[key])
    attempts+=1
    if attempts==2 then error("response lost") end
    return writes[key]
end
local sessions,errors=0,0
local scheduler={spawn=function(fn,...) fn(...) end,wait=function() return false end}
local join,leave,shutdown=Profiles.start(fakeStore,function()
    sessions+=1
    return tostring(sessions)
end,scheduler,function() errors+=1 end)
local firstOwner=Sim.new(1,12)
join(firstOwner)
firstOwner.points,firstOwner.nest=120,2
leave(firstOwner)
local returning=Sim.new(3,12)
join(returning)
assert(returning.history==120 and returning.points==0 and returning.nest==2 and errors==1)
local neighbor=Sim.new(1,13)
join(neighbor)
assert(neighbor.history==0 and neighbor.nest==1)
returning.points=10
shutdown()
assert(writes.user_12.total==130 and writes.user_13.total==0)
print("Reconnect, retry, second owner and shutdown save OK")

do
    -- Two servers, one account. Drive the one-second worker without waiting on wall time.
    local clock,attempt,offline=1000,0,0
    local storage={row=Profiles.merge(nil,"legacy",120,2,1)}
    function storage:UpdateAsync(_,update)
        attempt+=1
        if offline>0 then offline-=1;error("offline") end
        local nextRow=update(self.row)
        if nextRow then self.row=nextRow end
        return nextRow
    end
    local function profileServer()
        local worker
        local tasks={wait=function()
            if coroutine.running()==worker then return coroutine.yield() end
            return true
        end,spawn=function(fn,actor)
            if actor then fn(actor) else
                worker=coroutine.create(fn)
                assert(coroutine.resume(worker))
            end
        end}
        local start,stop=Profiles.start(storage,function()
            sessions+=1
            return tostring(sessions)
        end,tasks,function() end,function() return clock end)
        return start,stop,function() assert(coroutine.resume(worker,true)) end
    end
    local startA,stopA,pollA=profileServer()
    local startB,stopB,pollB=profileServer()
    local alice,bob=Sim.new(1,33),Sim.new(2,33)
    local treasure=Meadow.new(Sim)
    local function visit(actor)
        actor.x,actor.z,actor.safe=590,-18,0
        treasure:step({actor},3)
    end
    offline=1
    startA(alice)
    visit(alice)
    assert(alice.points==0 and alice.profileState=="retry")
    clock+=1;pollA()
    assert(alice.history==120 and alice.returning and alice.prefs==35 and alice.nest==2)
    clock+=46;pollA()
    assert(attempt==2,"unchanged profile written before renewal")
    startB(bob);visit(bob)
    assert(bob.profileState=="waiting" and bob.points==0)
    alice.started,alice.prefs,alice.learned,alice.best=true,12,99,7
    visit(alice)
    assert(alice.points==50)
    pollA()
    assert(storage.row.total==170 and storage.row.discovered==9)
    alice.points+=3
    offline=5;stopA(alice)
    assert(storage.row.total==173 and not storage.row.owner)
    clock+=6;pollB()
    assert(bob.profileState=="ready" and bob.history==173 and bob.best==7 and bob.prefs==12 and bob.learned==99)
    bob.started=true;visit(bob)
    assert(bob.points==5)
    clock+=146;offline=1;pollB()
    assert(not Sim.active(bob) and bob.savePending)
    clock+=5
    local replacement=Sim.new(3,33)
    startA(replacement)
    stopB(bob)
    assert(bob.profileState=="lost" and storage.row.total==173)
    stopA(replacement)
    local flight=require("../src/shared/FlightState")
    local public=flight.new(Sim)({alice})[1]
    assert(not public.history and not public.prefs and not public.best and not public.profileState and public.discovered==8)
    local cache={}
    assert(flight.changes(alice,cache).prefs==12 and not flight.changes(alice,cache))
    local localRider=Sim.new(1,41)
    local localBot=Sim.new(2,0)
    localRider.profileState="ready"
    localRider.fight,localBot.fight=1,1
    localRider.x,localRider.z=0,15
    local publicPack,unpackRiders=flight.new(Sim)
    local stateCache={}
    flight.changes(localRider,stateCache)
    localRider.started=true
    assert(flight.changes(localRider,stateCache).started)
    local actors=unpackRiders(publicPack({localRider,localBot}))
    assert(not actors[1].started)
    for k,v in stateCache do actors[1][k]=v end
    assert(Sim.opponents(actors[1],actors[2]),"Owner must be able to aim at a rival after joining")
    local friends={Sim.new(1,11),Sim.new(2,12)}
    for _,friend in friends do friend.x,friend.z=590,-18 end
    local rewards=Meadow.new(Sim)
    rewards:step(friends,3)
    for _,friend in friends do assert(friend.points==50 and rewards:maskFor(friend)~=rewards.mask) end
    rewards:step(friends,6)
    assert(friends[1].points==50 and friends[2].points==50)
    rewards:step(friends,1923)
    assert(friends[1].points==55 and friends[2].points==55)
    local joinLocal,leaveLocal=Profiles.start(nil,function() return "local"..tostring(clock) end,scheduler,error)
    local beginner=Sim.new(1,91)
    joinLocal(beginner)
    assert(not beginner.returning and beginner.prefs==35 and beginner.learned==0 and beginner.best==0)
    beginner.started=true
    Sim.chain(beginner,true);Sim.chain(beginner,true)
    leaveLocal(beginner)
    clock+=1
    local veteran=Sim.new(4,91)
    joinLocal(veteran)
    assert(veteran.returning and veteran.best==2 and veteran.points==0 and veteran.history==beginner.points)
    leaveLocal(veteran)
    print("Profile fencing, retry, legacy restore, privacy and individual treasure OK")
end

do
    local roster={Sim.new(1,41),Sim.new(2,42),Sim.new(3,0),Sim.new(4,0)}
    local function restore(actor) Sim.assignHome(roster,actor,true) end
    local enterHome,exitHome=Profiles.start(nil,function()
        sessions+=1
        return "nest"..sessions
    end,scheduler,error)
    local host,guest=roster[1],roster[2]
    enterHome(host,restore)
    enterHome(guest,restore)
    assert(not Sim.chooseHome(roster,host,0,0) and not Sim.chooseHome(roster,host,1.5,0))
    assert(not Sim.chooseHome(roster,host,8,2) and not Sim.chooseHome(roster,host,8,3))
    assert(Sim.chooseHome(roster,host,8,1))
    assert(not Sim.chooseHome(roster,guest,8,1) and guest.site~=8)
    host.nest,host.discovered=2,8
    assert(Sim.chooseHome(roster,host,8,2) and Sim.chooseHome(roster,host,8,3))
    host.started=true
    assert(not Sim.chooseHome(roster,host,7,0))
    host.x,host.z=Sim.returnGate.x,Sim.returnGate.z
    for _=1,36 do Sim.preview(host,{x=0,z=0}) end
    assert(host.warps==1 and Sim.atHome(host) and host.x==54 and host.z==241)
    exitHome(host)
    roster[1]=Sim.new(1,0)
    assert(Sim.chooseHome(roster,guest,8,1))
    local returningOwner=Sim.new(3,41)
    roster[3]=returningOwner
    enterHome(returningOwner,restore)
    assert(returningOwner.site~=8 and returningOwner.favorite==8 and returningOwner.decor==3 and Sim.atHome(returningOwner))
    assert(Sim.chooseHome(roster,returningOwner,returningOwner.site,2) and returningOwner.favorite==8)
    local packed=require("../src/shared/FlightState").new(Sim)(roster)[3]
    assert(packed.site==returningOwner.site and packed.decor==2 and not packed.favorite)
    exitHome(returningOwner);exitHome(guest)
    roster[2],roster[3],roster[4]=Sim.new(2,0),Sim.new(3,0),Sim.new(4,41)
    enterHome(roster[4],restore)
    assert(roster[4].site==8 and roster[4].decor==2 and Sim.atHome(roster[4]))
    exitHome(roster[4])
    for seed=0,63 do
        Sim.layout(seed)
        local group={}
        for slot=1,4 do
            local owner=Sim.new(slot,slot)
            group[slot]=owner
            Sim.assignHome(group,owner,false)
            owner.favorite=seed%8+1
            Sim.assignHome(group,owner,true)
            assert(Sim.available(group,owner,owner.site) and Sim.atHome(owner))
        end
    end
    Sim.layout(0)
    print("Nest conflict, restore, portal, privacy and decoration gates OK")
end

-- RBX-250: measured at fixed simulation steps, independent of render rate.
do
    local probe=Sim.new(1,1)
    probe.y,probe.ground=16,false
    local time=0
    while not probe.ground and time<180 do
        Sim.preview(probe,{x=0,z=0})
        time+=1
    end
    assert(time>=56 and time<=63)
    probe.y,probe.ground,probe.vy=16,false,18
    local steps=math.floor(Sim.diveTime(16,18)/Sim.dt+.5)
    for n=1,steps do
        Sim.preview(probe,{x=0,z=0,dive=true})
        assert(probe.ground==(n==steps))
    end
    for n=1,14 do Sim.preview(probe,{x=1,z=0,tap=n==1 or n==4}) end
    assert(probe.beat==2 and probe.vx>17)
    for n=1,14 do Sim.preview(probe,{x=0,z=0}) end
    assert(probe.vx<1.9)
    print("Fall, dive estimate, two taps 50 ms apart and air brake OK")
end

do
    for _,heldSteps in {0,1,3,60} do
        local springField,r=Meadow.new(Sim),Sim.new(1,1)
        local function lineUp(t)
            r.x,r.z=Meadow.position(springField.items[bug],bug,t)
            r.y,r.vy,r.ground=1.2,-31,false
        end
        lineUp(1)
        local cmd={x=0,z=0,dive=true}
        Sim.step({r},{cmd},1,springField)
        local peak=r.y
        for t=2,60 do
            cmd.dive=t<=heldSteps+1
            Sim.step({r},{cmd},t,springField)
            peak=math.max(peak,r.y)
        end
        assert(r.bugs==1 and peak-.97>=4 and peak-.97<=5)
        cmd.dive=false
        Sim.step({r},{cmd},61,springField)
        cmd.dive=true
        Sim.step({r},{cmd},62,springField)
        assert(r.dive)
        springField=Meadow.new(Sim)
        lineUp(63)
        Sim.step({r},{cmd},63,springField)
        assert(r.bugs==2 and r.vy==16)
        print("Ladybug held steps, lift",heldSteps,peak-.97)
    end
end

do
    local function measure(id,gold,resist)
        local caster,mark=Sim.new(1,1),Sim.new(2,2)
        caster.x,caster.z,caster.safe,caster.power,caster.primed=0,0,0,id,gold
        mark.x,mark.z,mark.safe=3,0,0
        if id==2 then caster.y,caster.ground=.6,false end
        local cmds={{x=1,z=0,use=true},{x=0,z=0}}
        local peak=0
        for t=1,27 do
            Sim.step({caster,mark},cmds,t)
            if mark.impactId>0 and cmds[1].x==1 then
                local duration=({[0]=18,39,48,33})[id]+(if gold then 12 else 0)
                assert(mark.stun==duration)
                local copy=table.clone(mark)
                for n=1,5 do Sim.preview(copy,{x=0,z=0,tap=n%2==1}) end
                assert(copy.stun==duration-5-(if duration>=33 then duration//2 else 0))
                assert(copy.guard==copy.stun+36 and not Sim.canShake(copy))
            end
            if mark.impactId>0 then
                cmds[1].x=0
                cmds[2].x,cmds[2].run=resist and -1 or 0,true
            end
            peak=math.max(peak,mark.x-3)
        end
        assert(caster.strike==1 and mark.impactId==1 and not mark.egg)
        return peak
    end
    for id=0,3 do
        local normal,gold,neutral=measure(id,false,true),measure(id,true,true),measure(id,false,false)
        local minPush=({[0]=3,3,5,4})[id]
        assert(normal>=minPush and normal<=minPush+2 and gold>normal and neutral>=normal)
        print("Push, resisted / gold / neutral",id,normal,gold,neutral)
    end
end

do
    -- Start out of range and enter halfway through the rising column.
    local source,mark=Sim.new(1,1),Sim.new(2,2)
    source.x,source.z,source.power,source.primed=0,0,1,true
    mark.x,mark.z,mark.safe=11,0,0
    local cmds={{x=0,z=0,use=true},{x=0,z=0}}
    Sim.step({source,mark},cmds,1)
    assert(source.casts==0 and source.primed and source.mana==100)
    source.safe,source.grace,cmds[1].use=0,.1,true
    Sim.step({source,mark},cmds,2)
    assert(source.casts==0 and source.primed and source.mana==100)
    source.grace,cmds[1].use=0,true
    for t=3,14 do Sim.step({source,mark},cmds,t) end
    assert(source.strike==0 and source.y>6)
    mark.x=5
    for t=15,32 do Sim.step({source,mark},cmds,t) end
    assert(source.strike==1 and mark.impactId==1)
    print("Protection, gold preservation and sustained tornado OK")
end

do
    local function drop(d)
        local u,v=Sim.new(1,1),Sim.new(2,2)
        u.x,u.y,u.z,u.vy,u.ground,u.safe=d,3,0,-26,false,0
        v.x,v.z,v.safe=0,0,0
        local cmd={{x=0,z=0,dive=true},{x=0,z=0}}
        Sim.step({u,v},cmd,1)
        return u,v,cmd
    end
    local u,v,cmd=drop(2.15)
    assert(u.skim==1 and u.kills==0 and u.vy==10 and v.stun==21 and not v.egg)
    u.x,u.y,u.vy=0,2.6,-12
    Sim.step({u,v},cmd,2)
    assert(v.egg and v.stun==0 and u.kills==1)
    for _,hold in {true,false} do
        local r,enemy,c=drop(1.9)
        c[1].dive=hold
        for t=2,20 do Sim.step({r,enemy},c,t) end
        assert(enemy.egg and r.y>5 and not r.dive)
    end
    for _,taps in {true,false} do
        local caster,mark=Sim.new(1,1),Sim.new(2,2)
        caster.x,caster.y,caster.z,caster.safe,caster.power,caster.ground=0,.6,0,0,2,false
        mark.x,mark.z,mark.safe=4,0,0
        local c={{x=0,z=0,use=true},{x=0,z=0}}
        Sim.step({caster,mark},c,1)
        assert(mark.stun==48)
        c[2].hold=true
        local elapsed=0
        while mark.stun>0 do
            elapsed+=1
            c[2].tap=taps and elapsed%5==1
            c[2].use=true
            Sim.step({caster,mark},c,elapsed+1)
            assert(mark.beat==0 and mark.casts==0 and elapsed<=48)
        end
        assert(elapsed==(if taps then 24 else 48) and mark.guard==36)
        caster.x,caster.y,caster.ground,c[1].use=mark.x-3,.6,false,true
        Sim.step({caster,mark},c,66)
        assert(caster.casts==2 and mark.impactId==1)
    end
    for power=0,3 do
        local w,r=Meadow.new(Sim),Sim.new(1,1)
        local p={kind="bug",x=0,y=.97,z=118}
        w.items={p}
        local x,z=Meadow.position(p,1,1)
        r.x,r.z,r.safe,r.power=x-2.5,z,0,power
        if power==2 then r.y,r.ground=.6,false end
        local cmdBug={{x=1,z=0,use=true}}
        Sim.step({r},cmdBug,1,w)
        Sim.step({r},cmdBug,2,w)
        assert(w.stops["1"]==91 and r.strike==1 and r.bugs==0)
        r.x,r.y,r.z,r.ground,r.vx,r.vy,r.vz,r.boost=x,0,z,true,0,0,0,0
        w:step({r},50)
        assert(r.bump==0)
        r.py,r.y,r.px,r.pz=1.2,.8,x,z
        w:step({r},51)
        assert(r.bugs==1 and not next(w.stops))
    end
    print("Skim, finish, held dive, recovery, immunity and four bug powers OK")
end

do
    local locations={}
    for seed=0,63 do
        Sim.layout(seed)
        for i,n in Sim.nests do
            locations[n.x..","..n.z]=true
            local actor=Sim.new(i,i)
            assert(Sim.atHome(actor) and Sim.garden(n.x,n.z))
            assert(n.x^2+n.z^2<(Sim.coast-8)^2 and Sim.floor(n.x,100,n.z)==0)
            for j=1,i-1 do
                local other=Sim.nests[j]
                assert((n.x-other.x)^2+(n.z-other.z)^2>=30^2)
            end
            actor.x,actor.z=Sim.returnGate.x,Sim.returnGate.z
            for _=1,36 do Sim.preview(actor,{x=0,z=0}) end
            assert(actor.warps==1 and Sim.atHome(actor))
        end
    end
    Sim.layout(0)
    local sites=0
    for _ in locations do sites+=1 end
    assert(sites==8 and #Sim.pads==70)
    for _,p in Sim.pads do
        local bottom=p.y-Sim.depth
        for _,wall in Sim.routes.blocks do
            local gapX=p.x-math.clamp(p.x,wall[1],wall[2])
            local gapZ=p.z-math.clamp(p.z,wall[3],wall[4])
            assert(gapX^2+gapZ^2>=p.r^2 or bottom>=wall[6] or p.y+3.4<=wall[5],"Pad crosses cave")
        end
        for _,column in Sim.rocks do
            assert((p.x-column.x)^2+(p.z-column.z)^2>=(p.r+column.r)^2 or bottom>=column.y+3.4,"Low clearance")
        end
        for j=1,16 do
            local theta=math.pi*j/8
            assert(Sim.floor(p.x+math.cos(theta)*(p.r-.01),p.y,p.z+math.sin(theta)*(p.r-.01))==p.y,tostring(p.x)..'/'..p.z)
        end
    end
    local w=Meadow.new(Sim)
    local riders={}
    for i=1,4 do riders[i]=Sim.new(i,i) end
    for i,p in w.items do
        assert(p.y>=Sim.floor(p.x,p.y,p.z)+.8,"Buried pickup "..i)
        local r=riders[i%4+1]
        r.x,r.z,r.y=p.x,p.z,55
        w:step(riders,i)
        assert(table.find(w.active,i))
        if p.kind~="bug" then
            for _,pad in Sim.pads do
                assert((p.x-pad.x)^2+(p.z-pad.z)^2>(pad.r+1)^2 or p.y>=pad.y+1 or p.y<=pad.y-4.5)
            end
        end
    end
    w:step({},999)
    assert(#w.active==0)
    print("64 layouts, returns, platform edges, sector handoff and item clearance OK")
end

do
    local swimmer,shellRider,c,d=Sim.new(1,1),Sim.new(2,2),Sim.new(3),Sim.new(4,4)
    local riders={swimmer,shellRider,c,d}
    local keys={[1]={x=0,z=0},[2]={x=0,z=0},[4]={x=0,z=0}}
    local ai=Bots.new(Sim)
    swimmer.x,swimmer.z,swimmer.y,swimmer.points,swimmer.ground,swimmer.safe=270,30,-9.4,27,false,0
    swimmer.vy=-12
    shellRider.x,shellRider.z,shellRider.egg,shellRider.age,shellRider.safe,shellRider.fight=185,1,true,4,0,2
    c.x,c.z,c.stun,c.safe=185,-1,12,0
    d.x,d.z,d.safe,d.fight=175,0,0,2
    c.pusher,c.pusherId,c.lastPush=4,4,.4
    local preview=table.clone(swimmer)
    Sim.preview(preview,keys[1])
    Sim.step(riders,keys,1,nil,ai)
    assert(swimmer.wet==90 and shellRider.wet==90 and c.wet==90)
    local sink=Prediction.new(Sim)
    local submerged=sink(swimmer,keys[1],.2)
    assert(submerged.y<Sim.routes.sea and submerged.wet==78)
    local rescued=sink(swimmer,{x=0,z=0,tap=true},Sim.dt)
    assert(rescued.wet==0 and rescued.y>Sim.routes.sea)
    for t=1,90 do Sim.preview(preview,keys[1]);Sim.step(riders,keys,t,nil,function() return {x=0,z=0} end) end
    assert(swimmer.cause=="water" and swimmer.defeat==preview.defeat and swimmer.defeat==90 and shellRider.cause=="water")
    assert(c.cause=="water" and d.points==3 and d.reward==0 and not shellRider.egg)
    for t=2,91 do
        keys[1].tap,keys[1].use=true,true
        Sim.step(riders,keys,t,nil,ai)
    end
    assert(swimmer.defeat==0 and swimmer.points==27 and swimmer.energy==100 and swimmer.safe==2 and swimmer.casts==0)
    assert(Sim.atHome(swimmer) and Sim.zone(shellRider.x,shellRider.z)==Sim.arena and Sim.zone(c.x,c.z)==Sim.arena and d.points==3)
    shellRider.x,shellRider.z,shellRider.lastPush,shellRider.pusher,shellRider.pusherId=186,0,1,4,999
    Sim.step(riders,keys,92,nil,ai)
    for t=1,90 do Sim.step({shellRider,d},keys,t) end
    assert(d.points==3 and shellRider.cause=="water")
    swimmer.x,swimmer.z,swimmer.y,swimmer.safe=-193,-48,8,0
    Sim.step({swimmer},keys,1)
    swimmer.x,swimmer.y=-182,0
    Sim.step({swimmer},keys,2)
    assert(swimmer.heat>0 and swimmer.vy>0)
    swimmer.vy=0
    Sim.step({swimmer},keys,3)
    assert(swimmer.cause=="lava")
    for t=3,92 do Sim.step({swimmer},keys,t) end
    assert(swimmer.y==8 and swimmer.x==-193 and swimmer.z==-48 and swimmer.safe==2)
    swimmer.x,swimmer.y,swimmer.z=681,18,0
    Sim.step({swimmer},keys,93)
    assert(swimmer.cause=="void")
    local bird=Sim.new(1,1)
    bird.x,bird.y,bird.z=427,0,-12
    for _=1,36 do Sim.preview(bird,idle) end
    assert(bird.warps==1 and Sim.atHome(bird))
    bird.x,bird.y,bird.z,bird.ground,bird.vy=0,8.5,-195,false,16
    Sim.preview(bird,idle)
    assert(bird.vy<0 and bird.y<8.61)
    bird.x,bird.y,bird.z,bird.vx=12.95,0,-193,18
    Sim.preview(bird,{x=1,z=0})
    assert(bird.x==13 and bird.vx==0)
    local bugField=Meadow.new(Sim)
    bugField.items={{kind="bug",x=186,z=0,y=.97}}
    bird.x,bird.z=184,2
    bugField:step({bird},12)
    assert(bugField.untilTick[1]==192 and bird.bugs==0)
    print("Falls, prediction, simultaneous deaths, disconnected pusher, bot, bug, lava, sky gate and cave OK")
end

do
    -- Traverse the stepping stones with normal inputs and wait for recharge on each.
    local pilot=Sim.new(1,1)
    pilot.x,pilot.z,pilot.safe=254,0,0
    for _,p in Sim.routes.pads do
        if p.route~="sky" then continue end
        local landed=false
        for t=1,240 do
            local dx,towardZ=p.x-pilot.x,p.z-pilot.z
            local cmd={x=dx/4,z=towardZ/4,tap=pilot.vy<5 and (pilot.y<p.y or (pilot.y<p.y+1 and dx*dx+towardZ*towardZ>p.r^2))}
            Sim.preview(pilot,cmd)
            if pilot.ground and pilot.y==p.y and dx*dx+towardZ*towardZ<p.r^2 then landed=true;break end
            assert(pilot.defeat==0)
        end
        assert(landed,"unreachable sky pad "..p.x)
        for t=1,80 do Sim.preview(pilot,idle) end
        assert(pilot.energy==100)
    end
    print("Sky route via ordinary flaps OK")
end

do
    local hunter2,egg2=Sim.new(1,1),Sim.new(2,2)
    hunter2.x,hunter2.z,hunter2.safe,hunter2.fight=175.7,0,0,2
    egg2.x,egg2.z,egg2.safe,egg2.fight,egg2.age,egg2.egg=176.3,0,0,2,2,true
    Sim.step({hunter2,egg2},{{x=0,z=0},{x=0,z=0}},1)
    assert(egg2.wet>0 and hunter2.reward==0 and hunter2.points==0)
    local rescuer=Sim.new(4)
    rescuer.x,rescuer.z,rescuer.vx,rescuer.vy,rescuer.y,rescuer.ground=175,0,10,-1,1,false
    local avoidance=Bots.new(Sim)(rescuer,{rescuer},1)
    assert(avoidance.tap and avoidance.x<0)
    local explorer=Sim.new(1,1)
    explorer.x,explorer.z,explorer.vy,explorer.y,explorer.ground=266,50,-9,-3,false
    Sim.preview(explorer,{x=-1,z=0,tap=true})
    assert(explorer.vy>0 and explorer.defeat==0)
    print("Water precedes capture, AI rescue and below-coast recovery OK")
end

do
    local thief=Sim.new(1,1)
    local commands={{x=0,z=0},{x=0,z=0}}
    local function eat(id)
        local victim=Sim.new(2,2)
        victim.x,victim.z,victim.egg,victim.age,victim.power,victim.safe=140,0,true,2,id,0
        thief.x,thief.z,thief.safe=140,0,0
        Sim.step({thief,victim},commands,1)
        assert(victim.defeat==Sim.defeatSteps)
    end
    eat(3)
    assert(thief.power==3 and thief.offer==0 and thief.discovered==4)
    thief.mana=0
    eat(1)
    local priorSerial=thief.reward
    assert(thief.offer==1 and thief.mana==20)
    eat(2)
    commands[1].accept=priorSerial
    Sim.step({thief},commands,2)
    assert(thief.offer==2 and thief.power==3 and thief.points==15)
    commands[1].accept=thief.reward
    Sim.step({thief},commands,3)
    assert(thief.offer==0 and thief.power==2 and thief.discovered==6 and thief.mana==40)
    eat(2)
    assert(thief.mana==100 and thief.offer==0)
    eat(3)
    for t=1,1200 do Sim.step({thief},commands,t) end
    assert(thief.offer==3 and thief.power==2)
    commands[1].accept=-thief.reward
    Sim.step({thief},commands,1201)
    assert(thief.offer==0 and thief.power==2)
    thief.egg,thief.age,thief.original=true,5.49,2
    Sim.step({thief},commands,1)
    assert(thief.power==2 and not thief.egg)
    thief.x,thief.z=186,0
    Sim.step({thief},commands,2)
    assert(thief.wet==90)
    commands[1].tap=true
    Sim.step({thief},commands,3)
    assert(thief.wet==0 and thief.vy==16)
    thief.y,thief.vy=0,0
    for t=1,181 do Sim.step({thief},commands,t) end
    assert(thief.defeat==0 and thief.wet==0 and thief.power==2 and thief.safe==2)
    print("Power offers, stale input, full refill, explicit keep, egg and water recovery OK")
end

do
    local scout=Sim.new(1,1)
    local cmd={{x=0,z=0}}
    local gems=Meadow.new(Sim)
    scout.x,scout.z,scout.power,scout.safe=451,2,2,0
    gems:step({scout},3)
    assert(scout.loot==0)
    scout.y,scout.ground,cmd[1].use=.4,false,true
    Sim.step({scout},cmd,6,gems)
    assert(scout.loot==1 and scout.primed and scout.points==5)
    scout.x,scout.z=590,-18
    gems:step({scout},9)
    assert(scout.points==55 and bit32.band(scout.discovered,8)>0)
    gems:step({scout},2001)
    assert(scout.points==60)
    assert(Sim.routes.cave(506,2,30) and Sim.routes.land(526,0,2))
    assert(Sim.floor(461,45,51)==11)
    for n=1,5 do Sim.chain(scout,true) end
    assert(scout.points==103 and scout.combo==5)
    print("Secret, island, first treasure and combo cap OK")
end

do
    local R=require("../src/shared/Coronation")
    local run=R.new(Sim)
    local firstRider,secondRider,bot=Sim.new(1,11),Sim.new(2,12),Sim.new(3)
    local function land(r,i)
        local p=R.stones[i]
        r.x,r.y,r.z,r.py=p.x,0,p.z,1
    end
    land(bot,1)
    land(firstRider,1)
    firstRider.py=0
    assert(run({firstRider,bot},1)==0 and not Sim.hasDecor(firstRider,4))
    land(firstRider,1)
    firstRider.egg=true
    assert(run({firstRider},2)==0)
    firstRider.egg=false
    assert(run({firstRider},3)==1)
    land(firstRider,3)
    assert(run({firstRider},4)==0)
    land(firstRider,1)
    assert(run({firstRider},5)==1 and run({},1445)==0)
    for i=1,3 do
        local p=R.stones[i]
        firstRider.x,firstRider.z,firstRider.y,firstRider.vy,firstRider.ground=p.x,p.z,.1,-10,false
        Sim.step({firstRider},{[11]={x=0,z=0}},1500+i)
        assert(run({firstRider},1500+i)==(if i==3 then -1503 else i),"landing "..i)
    end
    assert(firstRider.decor==4 and firstRider.points==0 and Sim.hasDecor(firstRider,4))
    local row=Profiles.merge(nil,"royal",0,1,firstRider.discovered)
    assert(Profiles.merge(row,"royal",0,1,8).discovered==24)
    secondRider.decor=1
    run({secondRider,bot},1504)
    assert(secondRider.discovered==0 and bot.discovered==0)
    land(secondRider,2)
    run({secondRider},1505)
    assert(secondRider.discovered==16 and secondRider.decor==1)
    assert(run({},2823)==3 and run({},5523)==0)
    land(firstRider,1)
    assert(run({firstRider},5524)==1 and run({secondRider},5525)==2)
    land(firstRider,3)
    assert(run({firstRider,secondRider},5526)==-5526)
    print("RBX-442 landings, co-op, cooldown and cosmetic OK")
end
