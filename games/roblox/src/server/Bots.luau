-- Private to one match. No AI state travels in rider snapshots.
local Bots={}
local function distance(x,z) return math.sqrt(x*x+z*z) end
local function steer(x,z)
    local d=math.max(1,distance(x,z))
    return {x=x/d,z=z/d,run=true}
end

local function retreat(s,a,tick)
    local d=math.max(1,distance(a.vx,a.vz))
    local side=if a.i%2==0 then 1 else -1
    s.cmd=steer((a.vx-side*a.vz*.45)/d,(a.vz+side*a.vx*.45)/d)
    s.untilTick=tick+48
    s.mode="retreat"
    s.failures+=1
    if s.failures>=2 then
        s.avoid,s.avoidUntil=s.target,tick+180
        s.failures=0
    end
    s.target=nil
end

function Bots.new(sim)
    local states={}
    -- A slot may change owners during the recovery window.
    local respite=setmetatable({},{__mode="k"})
    local function choose(a,s,list,tick)
        local best,score=nil,math.huge
        for _,b in list do
            if b==a or not sim.opponents(a,b) or (a.egg and b.egg) then continue end
            if b.id~=0 and b.egg then
                local training=sim.home(a.i)==sim.duel
                respite[b]=tick+(if training then 840 else 540)
                -- Leave the first escape to the learner, then give them time to hop.
                if training and (b.hit==1 or b.age<3) then continue end
            end
            if b.safe>0 then continue end
            local cost=distance(b.x-a.x,b.z-a.z)+.35*math.abs(b.y-a.y)
            if not b.egg and b.id~=0 and (respite[b] or 0)>tick then continue end
            if b.egg then
                cost-=if a.i==3 then 19 else 11
            else
                -- Rotate scouting duty, favoring interception over chasing from behind.
                if b.id~=0 and (tick//540)%3+1==(a.i-b.i)%4 and cost<55 then cost-=32 end
                for slot,other in states do
                    if slot~=a.i and list[slot]==other.actor and other.actor.id==0 and other.target==b then
                        cost+=if b.id~=0 then 1000 else 16
                    end
                end
            end
            if b==s.target then cost-=5 end
            if b==s.avoid and tick<s.avoidUntil then cost+=40 end
            if cost<score then best,score=b,cost end
        end
        return best
    end

    return function(a,list,tick,world)
        local s=states[a.i]
        if not s or s.actor~=a or s.egg~=a.egg then
            s={actor=a,strikeBase=a.strike,egg=a.egg,nextTick=0,mode="seek",failures=0,kills=a.kills,cmd={x=0,z=0}}
            states[a.i]=s
        end
        if a.stun>0 then
            s.mode,s.nextTick,s.ready="seek",tick+6,tick+15
            s.cmd.x,s.cmd.z,s.cmd.tap,s.cmd.dive,s.cmd.use=0,0,false,false,false
            return s.cmd
        end
        local home=sim.home(a.i)
        if sim.routes.risk(a.x+a.vx*.25,a.z+a.vz*.25,3)~="" or sim.routes.risk(a.x,a.z,4)~="" then
            s.mode,s.nextTick,s.target="return",tick+6,nil
            s.cmd=steer(home.x-a.x,home.z-a.z)
            s.cmd.tap=if a.wet>0 then a.wet<55 else (if a.egg then a.ground and a.hop==0 else a.y<5 and a.vy<=0)
            return s.cmd
        end
        local easy=home==sim.duel
        if s.target and (list[s.target.i]~=s.target or not sim.opponents(a,s.target)) then
            s.mode,s.target,s.nextTick="seek",nil,0
        end
        if not a.egg and s.mode=="retreat" and not sim.inside(home,a.x,a.z) then
            s.mode,s.nextTick="seek",0
        end
        if a.strike>s.strikeBase and a.power==3 then
            s.strikeBase=a.strike
            s.mode,s.nextTick,s.ready="seek",tick+15,tick+18
            s.cmd=if s.target then steer(s.target.x-a.x,s.target.z-a.z) else steer(a.vx,a.vz)
            return s.cmd
        end
        s.strikeBase=a.strike
        if a.grace>0 and a.knock==0 and a.spring==0 and a.power~=3 and sim.inside(home,a.x,a.z) and s.mode~="retreat" then retreat(s,a,tick) end
        if s.mode=="retreat" and tick<s.untilTick then return s.cmd end
        if tick<s.nextTick then return s.cmd end
        s.nextTick=tick+6
        -- Check real displacement at low frequency, including repeated blocked hops.
        if not s.check or tick>=s.check then
            local cmd=s.cmd
            if s.check and cmd.x^2+cmd.z^2>.4 and distance(a.x-s.x,a.z-s.z)<.65 then
                local side=if a.i%2==0 then 1 else -1
                s.mode,s.target,s.turn="turn",nil,tick+(if a.egg then 48 else 30)
                s.cmd=steer(-side*cmd.z-.35*cmd.x,side*cmd.x-.35*cmd.z)
            end
            s.x,s.z,s.check=a.x,a.z,tick+(if a.egg then 48 else 36)
        end
        if s.mode=="turn" then
            if tick<s.turn then
                s.cmd.tap=if a.egg then a.ground and a.hop==0 else a.vy<1 and a.y<12
                return s.cmd
            end
            s.mode="seek"
        end
        if s.mode=="dive" then
            if a.kills>s.kills then
                s.failures=0
            elseif tick<s.untilTick and not a.ground and a.y>s.target.y+1 then
                return s.cmd
            else
                retreat(s,a,tick)
                return s.cmd
            end
        end
        local b=choose(a,s,list,tick)
        if a.egg then
            s.cmd=if b then steer(a.x-b.x,a.z-b.z) else steer(home.x-a.x,home.z-a.z)
            s.cmd.tap=a.ground and a.hop==0
            return s.cmd
        end
        local outside=not sim.inside(home,a.x,a.z)
        local loot=not easy and world and (not outside or (not b and s.mode=="loot")) and world:target(a,tick)
        if outside and not b and (not loot or not sim.near(home,a.x,a.z,10)) then
            s.mode,s.target="return",nil
            s.cmd=steer(home.x-a.x,home.z-a.z)
            s.cmd.tap=a.y<6 and a.vy<1
            return s.cmd
        end
        if loot and not (b and b.egg and distance(b.x-a.x,b.z-a.z)<20) then
            s.mode,s.target="loot",nil
            s.cmd=steer(loot.x-a.x,loot.z-a.z)
            s.cmd.tap=a.y<loot.y-2 and a.vy<2
            s.cmd.dive=a.y>loot.y+2
            return s.cmd
        end
        if not b then
            s.target,s.mode=nil,"seek"
            local angle=tick/190+a.i*2.4
            s.cmd=steer(home.x+home.r*.48*math.sin(angle)-a.x,home.z+home.r*.36*math.cos(angle)-a.z)
            s.cmd.run=false
            return s.cmd
        end
        if b~=s.target or s.mode=="retreat" then
            s.ready=tick+(if easy then 90 else 21)+(a.i*5+tick)%13
        end
        s.target=b
        local dx,dz=b.x-a.x,b.z-a.z
        local d=distance(dx,dz)
        local gap=a.y-b.y
        if b.egg then
            s.mode="seek"
            local lead=if easy then .1 else math.clamp(d/24,.1,.44)
            s.cmd=steer(dx+lead*b.vx,dz+lead*b.vz)
            s.cmd.dive=gap>1.6
            s.cmd.tap=gap< -2 and a.vy<1
            return s.cmd
        end

        -- Allow for inertia, then commit to one line so opponents can dodge.
        local lead=if d>7 then math.min(1.4,d/14) else math.clamp(.18+gap*.025,.2,.4)
        if easy then lead*=.32 end
        local tx=dx+b.vx*lead-a.vx*.13
        local tz=dz+b.vz*lead-a.vz*.13
        local cmd=steer(tx,tz)
        s.cmd=cmd
        local clear=sim.floor(a.x,a.y,a.z)<=b.y+.01
        local aligned=distance(tx,tz)<2.7 and d<4.6
        if aligned and clear and gap>3.5 and gap<9 and tick>=s.ready then
            s.mode,s.untilTick,s.kills="dive",tick+29,a.kills
            cmd.dive=true
            cmd.use=not easy and not sim.protected(a) and a.power==2 and a.mana>=sim.cost
            return cmd
        end
        s.mode="seek"
        if gap<3.4 and d<5 then
            local side=if a.i%2==0 then -1 else 1
            cmd=steer(-dx*.65-side*dz,-dz*.65+side*dx)
            s.cmd=cmd
        end
        local ceiling=if a.i==2 then 6 else 5
        cmd.tap=gap<ceiling and a.vy<2 and a.y<27 and d<28
        cmd.dive=gap>10 and a.vy> -9
        local opportunity=(a.power==1 and gap<2 and gap> -8 and d<6)
            or (a.power==3 and math.abs(gap)<1.8 and d>5 and d<13)
            or (a.power==0 and d<4 and gap<2)
        if easy then cmd.run=false;return cmd end
        if opportunity and not sim.protected(a) and tick>=math.max(s.ready,s.nextCast or 0) and a.boost==0
            and a.mana>=sim.cost and not a.meteor then
            s.nextCast=tick+135
            cmd.use=true
        end
        return cmd
    end
end
return Bots
