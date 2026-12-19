-- Local targeting only. The server still decides contacts from normal movement.
local Target={}
local Tap=require(script.Parent.TapDive)
local V=Vector3.new
local yellow,green=Color3.fromHex("FFD64D"),Color3.fromHex("54FFA4")

local function blocked(a,b,sim)
    for _,p in sim.pads do
        if sim.crosses(a.X,a.Y,a.Z,b.X,b.Y,b.Z,p.x,p.y,p.z,p.r,sim.depth) then return true end
    end
    return false
end

local function marker(ui)
    local frame=Instance.new("Frame")
    frame.Name="Objetivo"
    frame.BackgroundTransparency=1
    frame.Visible=false
    frame.Size=UDim2.fromOffset(17,17)
    frame.AnchorPoint=Vector2.new(.5,.5)
    frame.Rotation=45
    frame.ZIndex=3
    frame.Parent=ui
    local stroke=Instance.new("UIStroke")
    stroke.Thickness=3
    stroke.Parent=frame
    local core=Instance.new("Frame")
    core.BorderSizePixel=0
    core.Size=UDim2.fromOffset(5,5)
    core.AnchorPoint=Vector2.new(.5,.5)
    core.Position=UDim2.fromScale(.5,.5)
    core.BackgroundColor3=Color3.fromHex("192834")
    core.Parent=frame
    return frame,stroke
end

local function brackets(ui)
    local frame=Instance.new("Frame")
    frame.AnchorPoint=Vector2.new(.5,.5)
    frame.BackgroundTransparency=1
    frame.Visible=false
    frame.Parent=ui
    for _,x in {0,1} do
        for _,y in {0,1} do
            for j=1,2 do
                local f=Instance.new("Frame")
                f.AnchorPoint=Vector2.new(x,y)
                f.Position=UDim2.fromScale(x,y)
                f.Size=UDim2.fromOffset(if j==1 then 13 else 4,if j==1 then 4 else 13)
                f.BackgroundColor3=yellow
                f.BorderSizePixel=0
                f.Parent=frame
                local outline=Instance.new("UIStroke",f)
                outline.Color=Color3.fromHex("19344D")
                outline.Transparency=.35
            end
        end
    end
    return frame
end

-- Preview a reachable landing point. Commit once so a moving rider can dodge.
function Target.new(ui,sim,bugs)
    local frame,stroke=marker(ui)
    local aim={}
    local untilTime,nextScan=0,0
    local wasDown=false
    local deadline,radius
    local indicators,targets={},{}
    local directed=false
    local lockAt=0
    local function hideTargets()
        for i in targets do indicators[i].Visible=false end
        table.clear(targets)
    end
    local function forget()
        aim.slot,aim.bug,aim.point,aim.owner=nil,nil,nil,nil
        frame.Visible=false
    end
    function aim.clear()
        forget()
        hideTargets()
        directed=false
        untilTime,nextScan,wasDown=0,0,false
    end
    function aim.rebound()
        aim.clear()
        wasDown=true
    end
    local function scan(a,list,move,now,touch,finger)
        local cam=workspace.CurrentCamera
        local from=V(a.x,a.y,a.z)
        local size=ui.AbsoluteSize
        local area=Tap.radius(math.min(size.X,size.Y))
        local missed=false
        local oldSlot,oldBug=aim.slot,aim.bug
        forget()
        hideTargets()
        local best=math.huge
        local function consider(p,i,id,vx,vz)
            local screenDistance
            if finger then
                local xy,seen=cam:WorldToScreenPoint(p)
                if not seen then return end
                screenDistance=(finger.X-xy.X)^2+(finger.Y-xy.Y)^2
                if screenDistance>area^2 or screenDistance>=best then return end
                missed=true
            end
            local gap=a.y-p.Y
            if gap<.2 or gap>17 or (a.x-p.X)^2+(a.z-p.Z)^2>9^2 then return end
            local time=sim.diveTime(gap,a.vy)
            local lead=math.min(.24,time)
            local point=p+V(vx*lead,0,vz*lead)
            local offset=V(point.X-a.x,0,point.Z-a.z)
            local d=offset.Magnitude
            local reach=if id then sim.reach.bug else sim.reach.dive
            if d>math.min(7,reach+time*sim.motion.air*.78) then return end
            local _,seen=cam:WorldToViewportPoint(point)
            if not seen then return end
            if touch then
                local eye=cam.CFrame.Position
                if Tap.blocked(sim,a.x,a.y,a.z,point.X,point.Y,point.Z)
                    or Tap.blocked(sim,eye.X,eye.Y,eye.Z,p.X,p.Y,p.Z) then return end
                if not finger and #targets<4 then
                    local k=#targets+1
                    indicators[k]=indicators[k] or brackets(ui)
                    targets[k]=p
                end
            elseif blocked(from,point,sim) or blocked(cam.CFrame.Position,p,sim) then return end
            if not finger and move:Dot(offset)<-.25*d then return end
            local score=screenDistance or d+.12*gap-2*move:Dot(offset)/math.max(.5,d)
            if not finger and ((i and i==oldSlot) or (id and id==oldBug)) then score-=.7 end
            if score>=best then return end
            best=score
            aim.slot,aim.bug,aim.point,aim.owner=i,id,point,i and list[i].id
            deadline,radius=now+time,reach
        end
        for i,b in list do
            if a.safe<=0 and a.grace<=0 and b.i~=a.i and not b.egg and b.safe<=0 and b.grace<=0 and sim.opponents(a,b) then
                consider(V(b.x,b.y+sim.reach.height,b.z),i,nil,b.vx,b.vz)
            end
        end
        for id,p in bugs do consider(p,nil,id,0,0) end
        return missed
    end

    function aim.touch(a,list,finger,now)
        if not Tap.ready(a) or now<untilTime or wasDown or a.dive then return nil end
        local missed=scan(a,list,Vector3.zero,now,true,finger)
        if not aim.point then
            nextScan=0
            return if missed then "miss" else nil
        end
        directed=true
        lockAt=now
        untilTime=now+.44
        return "hit"
    end

    function aim.step(a,list,move,down,tap,now,touch)
        local pressed=down and not wasDown
        wasDown=down
        if not Tap.ready(a) or tap then
            forget()
            hideTargets()
            directed=false
            untilTime,nextScan=0,0
            return move,false
        end
        if pressed or (not down and now>=untilTime and now>=nextScan) then
            directed=false
            scan(a,list,move,now,touch)
            nextScan=now+.05
        end
        if pressed then untilTime=now+.44 end
        local diving=now<untilTime or (down and untilTime>0)
        if diving then hideTargets() end
        if not aim.point then return move,diving end
        local p=aim.point
        local b=list[aim.slot]
        if diving and not directed and b and b.id==aim.owner then
            -- Track only the chosen rider. Never snap to a second target mid-dive.
            local lead=math.clamp(deadline-now,0,.24)
            p=V(b.x+b.vx*lead,b.y+sim.reach.height,b.z+b.vz*lead)
            aim.point=p
        end
        local offset=V(p.X-a.x,0,p.Z-a.z)
        if (aim.bug and not bugs[aim.bug]) or (aim.slot and (not b or b.egg or b.id~=aim.owner
            or a.safe>0 or a.grace>0 or b.safe>0 or b.grace>0 or not sim.opponents(a,b))) or a.y<p.Y
            or (not directed and move:Dot(offset)<-.25*offset.Magnitude) or blocked(V(a.x,a.y,a.z),p,sim) then
            forget()
            return move,diving
        end
        if not diving then return move,false end
        local time=math.max(.07,deadline-now)
        local desired=(offset-V(a.vx,0,a.vz)*math.min(.045,time*.55))/(sim.motion.air*math.max(.05,time-.045))
        if desired.Magnitude>1 then desired=desired.Unit end
        return move:Lerp(desired,.78),true
    end
    function aim.draw(pos)
        for k,p in targets do
            local xy,seen=workspace.CurrentCamera:WorldToScreenPoint(p)
            local mark=indicators[k]
            mark.Visible=seen
            if seen then
                local size=math.clamp(1550/math.max(1,xy.Z),42,74)
                mark.Size=UDim2.fromOffset(size,size)
                mark.Position=UDim2.fromOffset(xy.X,xy.Y)
            end
        end
        if #targets>0 then frame.Visible=false;return end
        if not aim.point then return end
        local p=aim.point
        local xy,visible=workspace.CurrentCamera:WorldToScreenPoint(p+V(0,.45,0))
        frame.Visible=visible
        if visible then
            local k=if directed then 1-math.clamp((os.clock()-lockAt)/.11,0,1) else 0
            frame.Size=UDim2.fromOffset(17+14*k,17+14*k)
            frame.Position=UDim2.fromOffset(xy.X,xy.Y)
            stroke.Color=if (pos.X-p.X)^2+(pos.Z-p.Z)^2<=radius^2 then green else yellow
        end
    end
    return aim
end
return Target
