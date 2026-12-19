local bell,thud,air="volume_slider.ogg","action_jump_land.mp3","action_jump.mp3"
return function(sound,sim)
    local music=require(script.Parent:WaitForChild("Soundtrack"))(sim)
    local pulse=sound(thud,.7,.12)
    local function loop(file,pitch)
        local v=sound(file,pitch,0)
        v.Looped=true
        v:Play()
        return v
    end
    local wind=loop("action_falling.ogg",.93)
    local water=loop("action_swim.mp3",.68)
    local drops=loop("action_swim.mp3",1.52)
    local steps=loop("action_footsteps_plastic.mp3",1)
    local flap,land,knock=sound(air,1.67,.11),sound(thud,1,.24),sound(thud,.8,.26)
    local dizzy=sound(bell,.72,.26)
    local spring=sound(air,1.05,.34)
    local powers={[0]=sound(air,1.62,.22),sound("action_get_up.mp3",1.53,.24),
        sound("impact_explosion_03.mp3",2.1,.19),sound(air,.69,.32)}
    local hit=sound(thud,1,.42)
    local accent=sound(bell,1,.19)
    local pitches={[0]=1.65,1.27,.65,.95}
    local reward={sound(bell,1,.23),sound(bell,1,.22),sound(bell,1,.24)}
    local duck=0
    local function events(a,old)
        if a.impactId>old.impactId then
            dizzy.PlaybackSpeed=.72
            dizzy:Play()
            task.delay(.09,function() dizzy.PlaybackSpeed=1.48 end)
        elseif a.skim>old.skim then knock:Play() end
        if a.bugs>old.bugs then
            spring.PlaybackSpeed=1.05
            spring:Play()
            task.delay(.07,function() spring.PlaybackSpeed=1.9 end)
        end
        if a.strike>old.strike then
            hit.PlaybackSpeed=pitches[a.power]
            hit.Volume=if a.strong then .6 else .44
            hit:Play()
            accent.PlaybackSpeed=if a.strong then 2.35 else 1.86
            accent:Play()
            duck=.17
        elseif a.grace>old.grace then knock:Play() end
        if a.casts~=old.casts then powers[a.power]:Play() end
        if a.reward>old.reward then
            duck=.62
            for i,v in reward do
                task.delay((i-1)*.09,function()
                    v.PlaybackSpeed=1.12*2^((i-1)*5/12)
                    v:Play()
                end)
            end
        elseif a.hit>old.hit or a.kills>old.kills then duck=.27 end
    end
    local previous,down=0,0
    local function update(a,dt,active,list,title,focused,royalGain)
        if a.beat~=previous and active then flap:Play() end
        previous=a.beat
        if a.ground and down>9 and active and a.lockout==0 then
            land.Volume=math.min(.32,down*.009)
            land:Play()
        end
        down=if a.ground then 0 else -a.vy
        local speed=math.sqrt(a.vx*a.vx+a.vz*a.vz)
        local run=active and a.ground and not a.egg
        steps.Volume=if run and speed>2 then .085 else 0
        steps.PlaybackSpeed=math.clamp(speed*.095,.84,1.55)
        wind.Volume=if active then math.clamp(down*.005,0,.26) else 0
        local inside=active and sim.routes.cave(a.x,a.y,a.z)
        water.Volume=if active then .13*math.max(0,1-math.sqrt(a.x^2+(a.z-sim.fallsZ)^2)/34) else 0
        drops.Volume=if inside then .09+.04*math.sin(os.clock()*1.8) else 0
        duck=math.max(0,duck-dt)
        music.update(a,list,dt,title,focused,duck,pulse,royalGain)
    end
    return {events=events,update=update,cycle=music.cycle,level=music.level,restore=music.restore}
end
