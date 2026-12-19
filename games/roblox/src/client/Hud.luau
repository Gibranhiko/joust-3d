local glyph=require(script.Parent.Glyph)
local dim=Color3.fromHex("425974")
local blue=Color3.fromHex("75D9FF")
local danger=Color3.fromHex("FF815E")
local white=Color3.fromHex("F4FCFF")
return function(ui,panel,sim,tones)
    local gold,mint=tones[3],tones[0]
    local root=Instance.new("Frame")
    root.Name="Recursos"
    root.Position=UDim2.fromOffset(12,10)
    root.Size=UDim2.fromOffset(164,67)
    root.BackgroundTransparency=1
    root.Parent=ui
    local air=panel(root,0,0,164,30,"",12)
    local wing=glyph(air,"wing",white,22)
    wing.Position=UDim2.fromOffset(18,15)
    local rail=panel(air,36,10,117,10,"",10)
    rail.BackgroundColor3=dim
    local bar=panel(rail,0,0,117,10,"",10)
    bar.BackgroundTransparency=0
    local magic=panel(root,0,34,164,33,"",12)
    local icons,stones={},{}
    for id,color in tones do
        local art=glyph(magic,id,color,22)
        art.Position=UDim2.fromOffset(18,16)
        art.Visible=false
        icons[id]=art
    end
    for i=1,5 do
        local stone=panel(magic,42+23*(i-1),10,13,13,"",10)
        stone.Rotation=45
        stone.BackgroundTransparency=0
        stone.UICorner.CornerRadius=UDim.new(0,3)
        stones[i]=stone
    end
    local badge=panel(magic,19,-3,16,16,"",13)
    badge.Visible=false
    badge.TextColor3=gold
    badge.ZIndex=3
    local score=panel(ui,-146,10,134,36,"",16)
    score.TextColor3=gold
    local lastEnergy,lastPower,lastUses,lastGold,lastStatus
    local previous,expires,delta,summary,lastGain=nil,0,0,"",false
    local batchStart=0
    local function update(a,list)
        local now=os.clock()
        if previous and a.points>previous then
            if now>=expires or now-batchStart>1.5 then batchStart,delta=now,0 end
            delta+=a.points-previous
            expires=now+1.15
            summary=(if a.combo>1 then "Combo ×"..a.combo.."  " else "").."+"..delta.." pts"
        elseif a.defeat>0 or (previous and a.points<previous) then
            expires=0
        end
        previous=a.points
        root.Visible=not a.egg and a.defeat==0
        score.Visible=a.defeat==0
        local text="★  "..a.points
        if a.fight~=0 then
            local rank=1
            for _,other in list do if other.points>a.points then rank+=1 end end
            text="#"..rank.."    "..text
        end
        local home=sim.sites[a.site]
        local goal=sim.threshold[a.nest]
        local near=goal and home and (a.x-home.x)^2+(a.z-home.z)^2<18^2
        local gain=now<expires and not a.egg
        if a.savePending then text..="\nGuardado pendiente"
        elseif gain then text..="\n"..summary
        elseif near then text..="\nNido "..math.min(goal,a.history+a.points).."/"..goal end
        if score.Text~=text then
            score.TextSize=if a.savePending or near or gain then 12 else 16
            score.Text=text
        end
        if gain or lastGain then
            lastGain=gain
            score.BackgroundTransparency=if gain then .12*math.clamp((now-expires+1.15)/.2,0,1) else .12
            score.BackgroundColor3=if gain then Color3.fromHex("50391D") else Color3.fromHex("112341")
        end
        if not root.Visible then return end
        local energy=math.clamp(math.ceil(a.energy),0,100)
        if lastEnergy~=energy then
            lastEnergy=energy
            bar.Size=UDim2.fromScale(energy/100,1)
            bar.BackgroundColor3=if energy<=20 then danger else mint
        end
        wing.Rotation=if energy<=20 then 15 else 0
        air.BackgroundColor3=if energy<=20 and os.clock()%1<.45 then Color3.fromHex("792E35") else Color3.fromHex("112341")
        local n=math.floor(a.mana/sim.cost)
        if lastPower~=a.power then
            if lastPower then icons[lastPower].Visible=false end
            icons[a.power].Visible=true
            lastPower=a.power
        end
        if lastUses~=n or lastGold~=a.primed then
            for i,stone in stones do
                stone.BackgroundColor3=if i>n then dim elseif a.primed then gold else blue
                stone.BackgroundTransparency=if i>n then .3 else 0
            end
            lastUses,lastGold=n,a.primed
        end
        local status=if n==0 then "!" elseif a.power==2 and a.ground then "↑" elseif a.primed then "★" else ""
        if lastStatus~=status then
            badge.Text=status
            badge.Visible=status~=""
            lastStatus=status
        end
    end
    return root,score,icons,update
end
