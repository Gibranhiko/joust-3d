-- One renewable writer per UserId. Keep v1 receipts for retries and existing saves.
local Profiles={}
local LEASE=150
function Profiles.merge(old,session,points,level,discovered)
    old=old or {version=1,total=0,level=1,receipts={}}
    assert(old.version==1 and old.total>=0 and old.total%1==0
        and old.level>=1 and old.level<=3 and old.level%1==0 and type(old.receipts)=="table")
    local receipts={}
    local previous=0
    for _,entry in old.receipts do
        if entry.key==session then previous=entry.value
        elseif #receipts<11 then table.insert(receipts,entry) end
    end
    table.insert(receipts,1,{key=session,value=math.max(previous,points)})
    local row=table.clone(old)
    row.total=old.total+math.max(0,points-previous)
    row.level=math.max(old.level,level)
    row.discovered=bit32.bor(old.discovered or 0,discovered or 0)
    row.receipts=receipts
    return row
end

function Profiles.start(store:any,makeToken:()->string,scheduler:any,onError:any,clock:any?)
    local now=clock or os.time
    local memory,active={},{}
    local closing=false
    local function flush(p)
        if p.busy or p.done then return end
        p.busy=true
        local a=p.actor
        repeat
            local at=now()
            local final=p.leaving
            local points,level,known=a.points,a.nest,a.discovered
            local prefs,learned,best,played=a.prefs,a.learned,a.best,a.started
            local favorite,decor=a.favorite,a.decor
            local denied=false
            local function update(old)
                denied=false
                -- A late writer cannot reacquire an expired session after a takeover.
                if p.loaded and (not old or old.owner~=p.token) then
                    if final and old and old.released==p.token then return old end
                    denied=true
                    return nil
                end
                if not p.loaded and old and old.owner and old.owner~=p.token and old.expires>now() then
                    denied=true
                    return nil
                end
                local row=Profiles.merge(old,p.token,points,level,known)
                if p.loaded then
                    row.prefs=prefs
                    row.favorite,row.decor=favorite,decor
                    row.learned=bit32.bor(row.learned or 0,learned)
                    row.best=math.max(row.best or 0,best)
                    row.played=row.played or played or false
                end
                if final then
                    row.owner,row.expires,row.released=nil,nil,p.token
                else
                    row.owner,row.expires=p.token,at+LEASE
                end
                return row
            end
            local ok,result=pcall(function()
                if store then return store:UpdateAsync(p.key,update) end
                local row=update(memory[p.key])
                if row then memory[p.key]=row end
                return row
            end)
            if not ok or not result then
                p.failures+=1
                a.savePending=true
                if ok and denied then
                    a.profileState=if p.loaded then "lost" else "waiting"
                    if p.loaded or p.leaving then p.done=true;break end
                else
                    if not p.loaded then a.profileState="retry" end
                    if p.failures==1 then onError("Eggbound | Profile pending",result) end
                end
                local delay=math.min(2^math.min(p.failures-1,4),if denied then 5 else 15)
                p.retry=now()+delay
                if not p.leaving then break end
                if now()>=p.deadline or p.failures>=14 or (closing and p.failures>=6) then
                    onError("Eggbound | Final save unconfirmed")
                    p.done=true
                    break
                end
                scheduler.wait(if closing then 1 else delay)
            else
                if not p.loaded then
                    a.prefs=result.prefs or 35
                    a.learned=result.learned or 0
                    a.best=result.best or 0
                    a.favorite,a.decor=result.favorite or 0,result.decor or 0
                    a.returning=result.played==true or result.total>0 or result.level>1 or result.discovered>0
                end
                p.failures,p.retry=0,nil
                a.history=result.total-points
                a.discovered=bit32.bor(a.discovered,result.discovered)
                a.nest=math.max(a.nest,result.level)
                p.favorite,p.decor=result.favorite or 0,result.decor or 0
                if not p.loaded and not p.leaving and p.onLoad then p.onLoad(a) end
                p.saved,p.level,p.known=points,result.level,result.discovered
                p.prefs,p.learned,p.best=prefs or a.prefs,learned or a.learned,best or a.best
                p.played=played
                p.nextSave,p.renew,p.expires=at+45,at+90,at+LEASE
                p.loaded=true
                a.savePending=false
                a.profileState=if now()<p.expires then "ready" else "retry"
                if final then p.done=true;break end
            end
        until not p.leaving
        p.busy=false
        if p.done then active[a]=nil end
    end
    local function join(a,onLoad)
        local p={actor=a,key="user_"..a.id,token=makeToken(),failures=0,onLoad=onLoad}
        a.profileState="loading"
        active[a]=p
        scheduler.spawn(flush,p)
    end
    local function leave(a)
        local p=active[a]
        if not p or p.leaving then return end
        p.leaving,p.deadline,p.failures=true,now()+90,0
        if not p.loaded and not p.busy and a.profileState=="waiting" then active[a]=nil;return end
        scheduler.spawn(flush,p)
    end
    scheduler.spawn(function()
        while scheduler.wait(1) do
            local t=now()
            for a,p in active do
                if p.leaving then continue end
                if p.loaded and t>=p.expires-5 then a.profileState="retry";a.savePending=true end
                if p.busy then continue end
                local due=p.retry and t>=p.retry
                if not p.retry and p.loaded then
                    local dirty=a.points~=p.saved or a.nest~=p.level or a.discovered~=p.known
                        or a.favorite~=p.favorite or a.decor~=p.decor
                        or a.prefs~=p.prefs or a.learned~=p.learned or a.best~=p.best or a.started~=p.played
                    due=t>=p.renew or (dirty and (t>=p.nextSave or a.nest>p.level
                        or bit32.band(a.discovered,24)~=bit32.band(p.known,24)))
                end
                if due then scheduler.spawn(flush,p) end
            end
        end
    end)
    local function shutdown()
        closing=true
        for a in active do leave(a) end
        local deadline=now()+25
        while next(active) and now()<deadline do scheduler.wait(.1) end
    end
    return join,leave,shutdown
end
return Profiles
