-- Local targeting only. The server still decides contacts from normal movement.
local Target={}
local V=Vector3.new
local yellow,green=Color3.fromHex("FFD64D"),Color3.fromHex("54FFA4")

-- Intersect the segment with the height slice of each pad, then test its radius.
local function blocked(a,b,pads)
    local delta=b-a
    local horizontal=delta.X^2+delta.Z^2
    for _,pad in pads do
        local low,high=0,1
        if math.abs(delta.Y)<.001 then
            if a.Y>pad.y or a.Y<pad.y-2.4 then continue end
        else
            local t=(pad.y-a.Y)/delta.Y
            local u=(pad.y-2.4-a.Y)/delta.Y
            low,high=math.max(0,math.min(t,u)),math.min(1,math.max(t,u))
            if low>high then continue end
        end
        local x,z=a.X-pad.x,a.Z-pad.z
        local t=math.clamp(-(x*delta.X+z*delta.Z)/math.max(.001,horizontal),low,high)
        if (x+t*delta.X)^2+(z+t*delta.Z)^2<=pad.r^2 then return true end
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
    core.Position=UDim2.fromOffset(6,6)
    core.BackgroundColor3=Color3.fromHex("192834")
    core.Parent=frame
    return frame,stroke
end

-- Preview a reachable landing point. Commit once so a moving rider can dodge.
function Target.new(ui,sim,bugs)
    local frame,stroke=marker(ui)
    local aim={}
    local untilTime,nextScan=0,0
    local wasDown=false
    local deadline,radius
    local function forget()
        aim.slot,aim.bug,aim.point,aim.owner=nil,nil,nil,nil
        frame.Visible=false
    end
    function aim.clear()
        forget()
        untilTime,nextScan,wasDown=0,0,false
    end
    function aim.rebound()
        aim.clear()
        wasDown=true
    end
    local function scan(a,list,move,now)
        local cam=workspace.CurrentCamera
        local from=V(a.x,a.y,a.z)
        local oldSlot,oldBug=aim.slot,aim.bug
        forget()
        local best=math.huge
        local function consider(p,i,id,vx,vz)
            local gap=a.y-p.Y
            if gap<.2 or gap>17 or (a.x-p.X)^2+(a.z-p.Z)^2>9^2 then return end
            local time=math.clamp(gap/34+(34+math.clamp(a.vy,-34,18))*.0036,.05,.65)
            local lead=math.min(.24,time)
            local point=p+V(vx*lead,0,vz*lead)
            local offset=V(point.X-a.x,0,point.Z-a.z)
            local d=offset.Magnitude
            local reach=if id then 2.15 else 1.85
            if d>math.min(7,reach+time*12) or move:Dot(offset)<-.25*d then return end
            local _,seen=cam:WorldToViewportPoint(point)
            if not seen or blocked(from,point,sim.pads) or blocked(cam.CFrame.Position,p,sim.pads) then return end
            local score=d+.12*gap-2*move:Dot(offset)/math.max(.5,d)
            if (i and i==oldSlot) or (id and id==oldBug) then score-=.7 end
            if score>=best then return end
            best=score
            aim.slot,aim.bug,aim.point,aim.owner=i,id,point,i and list[i].id
            deadline,radius=now+time,reach
        end
        for i,b in list do
            if a.safe<=0 and a.grace<=0 and b.i~=a.i and not b.egg and b.safe<=0 and b.grace<=0 and sim.opponents(a,b) then
                consider(V(b.x,b.y+2.55,b.z),i,nil,b.vx,b.vz)
            end
        end
        for id,p in bugs do consider(p,nil,id,0,0) end
    end

    function aim.step(a,list,move,down,tap,now)
        local pressed=down and not wasDown
        wasDown=down
        if a.ground or a.egg or a.meteor or a.boost>0 or tap then
            forget()
            untilTime,nextScan=0,0
            return move,false
        end
        if pressed or (not down and now>=untilTime and now>=nextScan) then
            scan(a,list,move,now)
            nextScan=now+.05
        end
        if pressed then untilTime=now+.56 end
        local diving=now<untilTime or (down and untilTime>0)
        if not aim.point then return move,diving end
        local p=aim.point
        local b=list[aim.slot]
        local offset=V(p.X-a.x,0,p.Z-a.z)
        if (aim.bug and not bugs[aim.bug]) or (aim.slot and (not b or b.egg or b.id~=aim.owner
            or a.safe>0 or a.grace>0 or b.safe>0 or b.grace>0 or not sim.opponents(a,b))) or a.y<p.Y
            or move:Dot(offset)<-.25*offset.Magnitude or blocked(V(a.x,a.y,a.z),p,sim.pads) then
            forget()
            return move,diving
        end
        if not diving then return move,false end
        local time=math.max(.07,deadline-now)
        local desired=(offset-V(a.vx,0,a.vz)*math.min(.07,time*.55))/(15*math.max(.05,time-.06))
        if desired.Magnitude>1 then desired=desired.Unit end
        return move:Lerp(desired,.78),true
    end
    function aim.draw(pos)
        if not aim.point then return end
        local p=aim.point
        local xy,visible=workspace.CurrentCamera:WorldToScreenPoint(p+V(0,.45,0))
        frame.Visible=visible
        if visible then
            frame.Position=UDim2.fromOffset(xy.X,xy.Y)
            stroke.Color=if (pos.X-p.X)^2+(pos.Z-p.Z)^2<=radius^2 then green else yellow
        end
    end
    return aim
end
return Target
