-- Each listener has an independent score. No tempo or pitch modulation.
local Run=game:GetService("RunService")
local Content=game:GetService("ContentProvider")
local Service=game:GetService("SoundService")
local levels={main=.66,regular=.47,fight=.61}
local tails={main=2.5,regular=3.4,fight=3.2}
return function(sim)
    local group=Instance.new("SoundGroup")
    group.Name="EggboundMusic"
    group.Volume=0
    group.Parent=Service
    local tracks,assets={},{}
    for _,id in {"main","regular","fight"} do
        local uri=script:GetAttribute(id)
        if not uri and Run:IsStudio() then uri="rbxasset://sounds/Eggbound-"..id..".mp3" end
        if not uri or uri=="" then continue end
        local voice=Instance.new("Sound")
        voice.Name=id
        voice.SoundId=uri
        voice.Volume=0
        voice.SoundGroup=group
        voice.Parent=Service
        tracks[id]={voice=voice,power=0,start=0}
        table.insert(assets,voice)
    end
    if #assets>0 then task.spawn(function() Content:PreloadAsync(assets) end) end
    -- One reusable tail for all loop boundaries. A scene change fades the tail too.
    local tail=Instance.new("Sound")
    tail.Volume=0
    tail.Name="LoopTail"
    tail.SoundGroup=group
    tail.Parent=Service
    local current,elapsed,duration=nil,0,1
    local loopTime,loopLength=0,0
    local loopId
    local grace,beat=0,0
    local volume=.85
    local function cycle()
        volume=if volume>.5 then .35 elseif volume>0 then 0 else .85
        return if volume==0 then "Sin música" elseif volume<.5 then "Música baja" else "Música normal"
    end
    local function change(id)
        local nextTrack=tracks[id]
        if id==current or not nextTrack or not nextTrack.voice.IsLoaded then return end
        for _,t in tracks do t.start=t.power end
        duration=if not current then .4 elseif current=="main" then 2 elseif id=="fight" then 1.5 else 3
        current,elapsed=id,0
        local voice=nextTrack.voice
        if not voice.IsPlaying then
            if voice.TimePosition>0 and voice.TimeLength-voice.TimePosition>tails[id] then
                voice:Resume()
            else
                voice.TimePosition=0
                voice:Play()
            end
        end
    end
    local function blend(dt)
        if not current then return end
        local t=tracks[current]
        local voice=t.voice
        if elapsed<duration then
            elapsed=math.min(duration,elapsed+dt)
            local u=math.sin(math.pi*.5*elapsed/duration)^2
            for id,v in tracks do
                v.power=v.start*(1-u)+(if id==current then u else 0)
                v.voice.Volume=levels[id]*math.sqrt(v.power)
                if elapsed==duration and id~=current and v.voice.IsPlaying then v.voice:Pause() end
            end
        end
        if loopLength>0 then
            local source=tracks[loopId]
            loopTime=math.min(loopLength,loopTime+dt)
            local angle=loopTime/loopLength*math.pi*.5
            local level=levels[loopId]*math.sqrt(source.power)
            tail.Volume=level*math.cos(angle)
            source.voice.Volume=level*math.sin(angle)
            if loopTime==loopLength then tail:Stop();loopLength=0 end
        elseif voice.IsLoaded and voice.TimeLength>0 and voice.TimeLength-voice.TimePosition<=tails[current] then
            -- Swap roles so the ending keeps playing while the introduction starts.
            tail.SoundId=voice.SoundId
            tail.Name=current
            tail.Volume=0
            tail.TimePosition=0
            tail:Play()
            t.voice,tail=tail,voice
            tail.Name="LoopTail"
            loopId=current
            loopTime,loopLength=0,math.max(.1,voice.TimeLength-voice.TimePosition)
        elseif not voice.IsPlaying and voice.IsLoaded then
            voice:Play()
        end
    end
    local function update(a,list,dt,title,active,duck,pulse,royalGain)
        local threat=a.egg or a.defeat>0
        if not title and a.fight~=0 then
            for _,b in list do
                if b.i~=a.i and sim.opponents(a,b) and (b.x-a.x)^2+(b.z-a.z)^2<32^2 then
                    threat=true
                    break
                end
            end
        end
        grace=if threat then 4 else math.max(0,grace-dt)
        local wanted=if title then "main" elseif grace>0 then "fight" else "regular"
        change(wanted)
        if current~=wanted and (not tracks[wanted] or not tracks[wanted].voice.IsLoaded)
            and (not current or current=="main" and not title) then change("regular") end
        blend(dt)
        local target=if not active then .24 elseif a.defeat>0 then .25 elseif duck>0 then .38 elseif a.egg then .78 else 1
        if royalGain then target=math.min(target,royalGain) end
        group.Volume+=(volume*target-group.Volume)*(1-math.exp(-dt*9))
        if a.egg and active then
            beat-=dt
            if beat<=0 then
                pulse:Play()
                beat=if a.age>=3 then .32 else .54
            end
        else beat=0 end
    end
    return {update=update,cycle=cycle,level=function() return volume end,
        restore=function(index) volume=({0,.35,.85})[index+1] end}
end
