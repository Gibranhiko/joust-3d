-- The profile is monotone. A retry after a lost response must never count a session twice.
local Profiles={}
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
    local total=old.total+math.max(0,points-previous)
    return {version=1,discovered=bit32.bor(old.discovered or 0,discovered or 0),total=total,level=math.max(old.level,level),receipts=receipts}
end

function Profiles.start(store:any,makeToken:()->string,scheduler:any,onError:any)
    local memory:{[string]:any}={}
    local active:{[any]:any}={}
    local function flush(p)
        if p.busy then return end
        p.busy=true
        local a=p.actor
        repeat
            local points,level,known=a.points,a.nest,a.discovered or 0
            if p.loaded and p.saved==points and p.level==level and p.known==known then break end
            local function update(old)
                return Profiles.merge(old,p.token,points,level,known)
            end
            local ok,result=pcall(function()
                if store then return store:UpdateAsync(p.key,update) end
                memory[p.key]=update(memory[p.key])
                return memory[p.key]
            end)
            if not ok or not result then
                onError("Eggbound | Profile pending",result)
                a.savePending=true
                p.failures+=1
                if not p.leaving or p.failures>=4 then break end
                scheduler.wait(1)
            else
                p.failures=0
                a.savePending=false
                a.history=result.total-points
                a.discovered=bit32.bor(a.discovered or 0,result.discovered)
                p.known=known
                a.nest=math.max(a.nest,result.level)
                p.saved,p.level,p.loaded=points,result.level,true
            end
        until not p.leaving
        p.busy=false
        if p.leaving then active[a]=nil end
    end
    local function join(a)
        local p={actor=a,key="user_"..a.id,token=makeToken(),
            failures=0,nextSave=os.clock()+45}
        active[a]=p
        scheduler.spawn(flush,p)
    end
    local function leave(a)
        local p=active[a]
        if not p then return end
        p.leaving=true
        p.failures=0
        scheduler.spawn(flush,p)
    end
    scheduler.spawn(function()
        while scheduler.wait(1) do
            for a,p in active do
                if not p.leaving and not p.busy and
                    (os.clock()>=p.nextSave or (p.loaded and a.nest>p.level and not a.savePending)) then
                    p.nextSave=os.clock()+45
                    scheduler.spawn(flush,p)
                end
            end
        end
    end)
    local function shutdown()
        for a,p in active do
            if not p.leaving then leave(a) end
        end
        while next(active) do scheduler.wait(.1) end
    end
    return join,leave,shutdown
end
return Profiles
