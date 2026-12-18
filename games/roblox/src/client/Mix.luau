-- Local-only. Set FloatingFeathers on this module to the approved rbxassetid:// URI.
local chords={{-5,2,6,11},{-3,4,7,12},{-8,-1,4,7},{-10,-3,0,5}}
local pattern={1,0,3,4,0,2,3,0}
local bell,thud,air="volume_slider.ogg","action_jump_land.mp3","action_jump.mp3"
return function(sound)
    local group=Instance.new("SoundGroup")
    group.Name="EggboundMusic"
    group.Parent=game:GetService("SoundService")
    local backing=script:GetAttribute("FloatingFeathers")
    local song
    if backing and backing~="" then
        song=sound(bell,1,.36)
        song.SoundId=backing
        song.SoundGroup=group
        song.Looped=true
        song:Play()
    end
    -- Reuse a small set of pitched voices when the recording is unavailable.
    local notes={}
    for i=1,5 do
        notes[i]=sound(if i==5 then thud else bell,1,.06)
        notes[i].SoundGroup=group
    end
    local function loop(file,pitch)
        local v=sound(file,pitch,0)
        v.Looped=true
        v:Play()
        return v
    end
    local wind=loop("action_falling.ogg",.93)
    local water=loop("action_swim.mp3",.68)
    local steps=loop("action_footsteps_plastic.mp3",1)
    local flap,land,knock=sound(air,1.67,.11),sound(thud,1,.24),sound(thud,.8,.26)
    local powers={[0]=sound(air,1.62,.22),sound("action_get_up.mp3",1.53,.24),
        sound("impact_explosion_03.mp3",2.1,.19),sound(air,.69,.32)}
    local reward={sound(bell,1,.23),sound(bell,1,.22),sound(bell,1,.24)}
    local gain,duck,phase,timer,tempo=.85,0,0,0,1
    local function cycle()
        gain=if gain>.5 then .35 elseif gain>0 then 0 else .85
        return if gain==0 then "Sin música" elseif gain<.5 then "Música baja" else "Música normal"
    end
    local function events(a,old)
        if a.grace>old.grace then knock:Play() end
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
    local function update(a,dt,active)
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
        wind.Volume=if active then math.clamp(down*.004,0,.19) else 0
        water.Volume=if active then .13*math.max(0,1-math.sqrt(a.x^2+(a.z+100)^2)/34) else 0
        duck=math.max(0,duck-dt)
        local mix=if not active then .1 elseif duck>0 then .24 else 1
        group.Volume+=(gain*mix-group.Volume)*math.min(1,dt*12)
        local target=if a.egg then (if a.age>=3 then 1.55 else 1.4) elseif a.fight~=0 then 1.09 else 1
        tempo+=(target-tempo)*math.min(1,dt*6)
        if song and song.IsLoaded then
            song.PlaybackSpeed=tempo
            return
        end
        timer-=dt*tempo
        if timer>0 then return end
        timer+=30/92
        local step=phase%8+1
        local chord=chords[phase//8+1]
        phase=(phase+1)%32
        local i=pattern[step]
        if i>0 then
            notes[i].PlaybackSpeed=.51*2^(chord[i]/12)
            notes[i].Volume=if i==1 then .10 else .057
            notes[i]:Play()
        end
        if step==1 or step==5 or (a.fight~=0 and step%2==1) then
            notes[5].PlaybackSpeed=if step==1 then .56 else 1.45
            notes[5]:Play()
        end
    end
    return {events=events,update=update,cycle=cycle}
end
