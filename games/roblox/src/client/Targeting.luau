-- Local targeting only. The server still decides contacts from normal movement.
local Target={}
local V=Vector3.new
local white,yellow,green=Color3.fromHex("FFFFFF"),Color3.fromHex("FFD64D"),Color3.fromHex("54FFA4")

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

function Target.new(ui,pads,bugs)
    local frame,stroke=marker(ui)
    local lock={}
    function lock.clear()
        lock.slot,lock.bug,lock.point,lock.owner=nil,nil,nil,nil
        frame.Visible=false
    end

    local function valid(own,p,limit)
        local from=V(own.x,own.y+1.4,own.z)
        return (p-from).Magnitude<=limit and not blocked(from,p,pads)
    end

    function lock.select(own,list,side)
        if not own or own.egg then return false end
        if lock.point and side==0 then lock.clear();return true end
        local cam=workspace.CurrentCamera
        local width=cam.ViewportSize.X
        local origin=if lock.point then cam:WorldToViewportPoint(lock.point).X else width*.5
        local best,selected,bug,point=math.huge,nil,nil,nil
        local function consider(p,i,id)
            local screen,seen=cam:WorldToViewportPoint(p)
            if not seen or not valid(own,p,34) or blocked(cam.CFrame.Position,p,pads) then return end
            if side~=0 and (screen.X-origin)*side<8 then return end
            local diff=V(p.X-own.x,0,p.Z-own.z)
            if diff:Dot(cam.CFrame.LookVector)<-2 then return end
            local score=diff.Magnitude+math.abs(screen.X-origin)/width*32+math.abs(p.Y-own.y)*.45
            if score<best then best,selected,bug,point=score,i,id,p end
        end
        for i,a in list do
            if a~=own and not a.egg and a.safe<=0 and i~=lock.slot then
                consider(V(a.x,a.y+2.55,a.z),i,nil)
            end
        end
        for id,p in bugs do
            if id~=lock.bug then consider(p,nil,id) end
        end
        if not point then return false end
        lock.slot,lock.bug,lock.point=selected,bug,point
        lock.owner=selected and list[selected].id
        return true
    end

    function lock.sync(own,list)
        if not lock.point then return end
        local a=list[lock.slot]
        local p=bugs[lock.bug]
        if a and a.id==lock.owner and not a.egg and a.safe<=0 then p=V(a.x,a.y+2.55,a.z) end
        if own.egg or not p or not valid(own,p,40) then lock.clear();return end
        lock.point=p
    end

    function lock.assist(a,move)
        if not lock.point or a.ground or a.vy>=0 or a.boost>0 then return move end
        local delta=lock.point-V(a.x,a.y,a.z)
        if delta.Y>=0 or delta.Y< -14 then return move end
        local offset=V(delta.X,0,delta.Z)
        local d=offset.Magnitude
        if d<.2 or d>7 or move:Dot(offset)<0 then return move end
        local help=offset.Unit*(.3*math.min(1,d/2)*(1-move.Magnitude))
        return move+help
    end

    function lock.draw(pos,dive)
        if not lock.point then return end
        local p=lock.point
        local xy,visible=workspace.CurrentCamera:WorldToScreenPoint(p+V(0,if lock.bug then 1 else 2.8,0))
        frame.Visible=visible
        if not visible then return end
        frame.Position=UDim2.fromOffset(xy.X,xy.Y)
        local radius=if lock.bug then 2.15 elseif dive then 1.85 else 1.45
        local aligned=(pos.X-p.X)^2+(pos.Z-p.Z)^2<=radius^2
        stroke.Color=if pos.Y<=p.Y then white elseif aligned then green else yellow
    end
    return lock
end
return Target
