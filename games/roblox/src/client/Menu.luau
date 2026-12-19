local User=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local Actions=game:GetService("ContextActionService")
local key=Enum.KeyCode
local navy=Color3.fromHex("10233C")
local white=Color3.fromHex("F4FCFF")
local mint=Color3.fromHex("72FDD5")
local gold=Color3.fromHex("FFDC68")
local function box(parent,kind,x,y,w,h)
    local b=Instance.new(kind)
    b.BorderSizePixel=0
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundTransparency=1
    b.Parent=parent
    return b
end
local function round(b,radius)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,radius)
end
local function text(parent,x,y,w,h,caption,size,color)
    local b=box(parent,"TextLabel",x,y,w,h)
    b.Text,b.Font,b.TextSize,b.TextColor3=caption,Enum.Font.GothamBold,size,color
    b.TextXAlignment=Enum.TextXAlignment.Left
    b.TextTruncate=Enum.TextTruncate.AtEnd
    return b
end
return function(ui,player,mix,effects,clear,sim,profile)
    local state={title=true,open=true,auto=true,rumble=true,learned=0,ready=false}
    local screen=Instance.new("ScreenGui")
    screen.Name="IslaCorona"
    screen.ResetOnSpawn=false
    screen.DisplayOrder=4
    screen.Parent=ui.Parent
    local shade=box(screen,"Frame",0,0,0,0)
    shade.Size=UDim2.fromScale(1,1)
    shade.BackgroundColor3=Color3.fromHex("07182F")
    shade.BackgroundTransparency=.04
    local gradient=Instance.new("UIGradient",shade)
    gradient.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.40,.09),
        NumberSequenceKeypoint.new(.78,1),NumberSequenceKeypoint.new(1,1)})
    local panel=box(shade,"Frame",0,0,380,432)
    local layout=require(script.Parent.MenuLayout)
    local scale=Instance.new("UIScale",panel)
    local island=text(panel,4,0,350,22,"★   I S L A   C O R O N A",15,gold)
    local heading=text(panel,0,33,380,70,"EGGBOUND",59,white)
    heading.Font=Enum.Font.GothamBlack
    local user=text(panel,4,103,366,26,player.DisplayName.."   @"..player.Name,17,mint)
    local summary=text(panel,4,344,375,24,"",16,gold)
    local finds=text(panel,4,369,375,23,"",15,mint)
    local status=text(screen,0,0,360,30,"",15,gold)
    status.AnchorPoint=Vector2.new(.5,0)
    status.Position=UDim2.new(.5,0,0,6)
    status.Size=UDim2.new(.48,0,0,36)
    status.TextWrapped=true
    status.TextXAlignment=Enum.TextXAlignment.Center
    status.BackgroundColor3=navy
    status.BackgroundTransparency=.06
    status.Visible=false
    round(status,10)
    local footer=text(panel,4,402,375,25,"",15,white)
    local buttons,arrows,rows={},{},{}
    local page,selected="home",1
    local show,draw
    local homeFocus,fromSettings=1,false
    local function resize()
        local s=screen.AbsoluteSize
        if s.X<1 or s.Y<1 or #rows==0 then return end
        local m=layout(s.X,s.Y,page,#rows)
        state.upright=m.upright
        scale.Scale=m.scale
        panel.Position=UDim2.fromOffset(m.x,m.y)
        panel.Size=UDim2.fromOffset(360,m.total)
        gradient.Rotation=if m.upright then -90 else 0
        local compact=m.top<80
        island.Visible=m.top>=118
        local start=if island.Visible then 23 else 0
        local inline=m.top<52
        local titleHeight=if inline then m.top-4 else m.top-start-28
        heading.Position=UDim2.fromOffset(2,start)
        heading.Size=UDim2.fromOffset(if inline then 145 else 356,titleHeight)
        heading.TextSize=if inline then 20 else math.clamp(titleHeight*.79,17,54)
        user.Position=UDim2.fromOffset(if inline then 148 else 4,if inline then 0 else m.top-26)
        user.Size=UDim2.fromOffset(if inline then 208 else 352,if inline then titleHeight else 23)
        user.TextWrapped=inline
        user.TextSize=if inline then 12 elseif compact then 14 else 16
        local bottom=m.top+#rows*m.step
        finds.Visible=m.detail==46
        summary.Position=UDim2.fromOffset(4,bottom)
        finds.Position=UDim2.fromOffset(4,bottom+22)
        summary.Size,finds.Size=UDim2.fromOffset(352,22),UDim2.fromOffset(352,22)
        footer.Visible=m.footer
        footer.Position=UDim2.fromOffset(4,m.total-25)
        footer.Size=UDim2.fromOffset(352,24)
        for i=1,#rows do
            local b=buttons[i]
            local y=m.top+(i-1)*m.step
            local pair=arrows[i]
            local split=page=="nest" and pair~=nil
            local h=m.step-4
            b.Position=UDim2.fromOffset(if split then 53 else 4,y)
            b.Size=UDim2.fromOffset(if split then 254 else 352,h)
            if pair then
                for j,arrow in pair do
                    arrow.Visible=split
                    arrow.Position=UDim2.fromOffset(if j==1 then 4 else 311,y)
                    arrow.Size=UDim2.fromOffset(45,h)
                end
            end
        end
    end
    screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    local owner,riders
    local lanes={"Oeste","Centro oeste","Centro este","Este"}
    local ornaments={[0]="Sin adorno","Girasol","Farol","Estrella","Patata dorada"}
    local function siteName(id)
        return (if id<=4 then "Jardín" else "Costa").." "..lanes[(id-1)%4+1]
    end
    local function explain()
        local draft=state.preview
        local changed=draft.site~=owner.site or draft.decor~=owner.decor
        user.Text=if changed then "Vista previa  ·  Pulsa Aplicar" elseif owner.favorite~=owner.site then "Terreno temporal" else "Nido de nivel "..owner.nest
        summary.Text=if draft.site==owner.favorite then "Tu terreno favorito" elseif draft.site==owner.site
            then "Favorito  ·  "..siteName(owner.favorite) else "Será tu nuevo favorito"
        finds.Text=if owner.nest<2 then "Farol · Construye el nivel 2" elseif not sim.hasDecor(owner,3)
            then "Estrella · Encuentra el cristal ancestral" else "Prueba tus adornos con las flechas"
    end
    local function cycleSite(step)
        local draft=state.preview
        repeat draft.site=(draft.site-1+(step or 1))%#sim.sites+1
        until sim.available(riders,owner,draft.site)
        explain()
    end
    local function cycleDecor(step)
        local draft=state.preview
        repeat draft.decor=(draft.decor+(step or 1))%(#ornaments+1) until sim.hasDecor(owner,draft.decor)
        explain()
    end
    local function apply()
        local draft=state.preview
        if not state.ready or not draft or draft.sent then return end
        if draft.site==owner.site and draft.decor==owner.decor then show("home");return end
        draft.sent=os.clock()
        user.Text="Colocando tu nido…"
        profile:FireServer("nest",draft.site,draft.decor)
    end
    profile.OnClientEvent:Connect(function(ok)
        local draft=state.preview
        if not draft or not draft.sent then return end
        if ok then draft.accepted=true else
            draft.sent=nil
            user.Text="Terreno ocupado · Elige otro"
        end
    end)
    function state.homes(a,list)
        owner,riders=a,list
        local draft=state.preview
        if not draft then return end
        if draft.accepted and draft.site==a.site and draft.decor==a.decor then
            show("home")
        elseif draft.sent and os.clock()-draft.sent>4 then
            draft.sent,draft.accepted=nil,nil
            user.Text="Vuelve a confirmar tu elección"
        elseif not draft.sent and not sim.available(list,a,draft.site) then
            draft.site=a.site
            buttons[1].Text=siteName(a.site)
            explain()
            user.Text="Terreno ocupado · Elige otro"
        end
    end
    local function sy(b) return if b then "Sí" else "No" end
    local function volume(v) return if v==0 then "Silencio" elseif v<.5 then "Bajo" else "Normal" end
    local function index(v) return if v==0 then 0 elseif v<.5 then 1 else 2 end
    function state.preferences()
        return index(mix.level())+3*index(effects.Volume)+(if state.rumble then 9 else 0)+(if state.auto then 18 else 0)
    end
    local messages={loading="Preparando tu nido…",waiting="Tu otra partida sigue abierta…",
        retry="Recuperando tu progreso…",lost="Sesión cerrada · Vuelve a entrar"}
    local greeting=user.Text
    local playText=messages.loading
    function state.profile(a)
        state.ready=a.profileState=="ready"
        if state.ready and not state.restored then
            local value=a.prefs
            mix.restore(value%3)
            effects.Volume=({0,.35,1})[(value//3)%3+1]
            state.rumble,state.auto=(value//9)%2==1,value>=18
            state.learned=a.learned
            state.restored=true
        end
        playText=messages[a.profileState] or (if a.returning then "Volver a jugar   ▶" else "Jugar   ▶")
        status.Text=messages[a.profileState] or ""
        status.Visible=not state.title and not state.ready
        if not state.title or page~="home" then return end
        if state.ready and a.returning then
            greeting=player.DisplayName.."   @"..player.Name
            local nextLevel=sim.threshold[a.nest]
            summary.Text=if nextLevel and a.history>=nextLevel then "Tu nido está listo para mejorar"
                elseif nextLevel then string.format("Nido %d   ·   %d / %d pts",a.nest,a.history,nextLevel)
                else string.format("Nido completo   ·   %d pts",a.history)
            local count=0
            for i=0,2 do count+=bit32.extract(a.discovered,i) end
            finds.Text="Poderes "..count.."/3   ·   Récord ×"..a.best..(if bit32.btest(a.discovered,8) then "   ·   Cristal ✓" else "")
        elseif state.ready then
            summary.Text="Explora el jardín y pisa catarinas"
            finds.Text="Mejora tu nido con "..sim.threshold[1].." puntos"
        end
        if page=="home" then
            user.Text=greeting
            buttons[1].Text=playText
            buttons[1].TextSize=if state.ready then 25 else 17
            buttons[2].Text=if state.ready and a.favorite~=a.site then "Mi nido  ·  Terreno temporal" else "Mi nido"
        end
    end
    draw=function()
        for i,b in buttons do
            if not rows[i] then continue end
            local on=i==selected
            local primary=(page=="home" and i==1) or (page=="nest" and i==3)
            b.BackgroundColor3=if on then gold elseif primary then mint else navy
            b.BackgroundTransparency=if on or primary then 0 else .06
            b.TextColor3=if on or primary then navy else white
            b.UIStroke.Enabled=on
        end
    end
    local function close()
        if state.title and not state.ready then return end
        clear()
        if state.title then state.launch=os.clock() end
        state.title,state.open=false,false
        shade.Visible=false
        ui.Enabled=true
    end
    local function back()
        if page=="help" and fromSettings then show("settings",5)
        elseif state.title then show("home",homeFocus) else close() end
    end
    local function activate(i,step)
        if not state.open or not rows[i] then return end
        if state.preview and state.preview.sent then return end
        if not state.ready and page=="home" and i==2 then return end
        if not state.restored and ((page=="home" and i==4) or (page=="settings" and i<5)) then return end
        local row=rows[i]
        if not row[2] then return end
        selected=i
        if page=="home" then homeFocus=i end
        draw()
        row[2](step)
        if row[3] then buttons[i].Text=if page=="nest" then row[3]() else row[1].."    ·    "..row[3]() end
    end
    local function controls()
        local mode=User.PreferredInput
        local pad=mode==Enum.PreferredInput.Gamepad
        local touch=mode==Enum.PreferredInput.Touch
        footer.Text=if pad then "Cruceta   ·   A aceptar   ·   B volver"
            elseif touch then "" else "↑ ↓   Elegir     Enter   Aceptar     ⌫   Volver"
        if page=="home" then
            footer.Text=if touch then "" elseif pad then "Cruceta para elegir   ·   A para jugar o abrir" else "↑ ↓   Elegir     Enter   Aceptar"
        elseif page=="nest" then
            footer.Text=if touch then "Usa las flechas para probar cambios"
                elseif pad then "◀ ▶ Cambiar   ·   A elegir   ·   B volver" else "← → Cambiar   ·   Enter elegir"
        elseif page=="settings" then
            footer.Text=if touch then "Toca un ajuste para cambiarlo" elseif pad then "◀ ▶ Cambiar   ·   B volver" else "← → Cambiar   ·   Tab volver"
        end
        if page~="help" then return end
        if touch then
            for i,line in {"Corre con la palanca al borde","Aletea o brinca si eres huevo","Toca al rival marcado para caer","Toca Poder o mantén Nido","Arrastra para girar la cámara"} do
                buttons[i].Text=line
            end
            user.Text="Pisa al rival y atrapa su huevo"
            footer.Text="El huevo te da su poder"
            return
        end
        local names=if pad then {"Palanca + RB","A / RT","B / LT","X / Mantén X","Palanca der."}
            else {"WASD + Shift","Espacio","Shift en aire","F / Mantén F","Ratón der."}
        for i,action in {"Correr","Volar / brincar","Picada","Poder / nido","Girar cámara"} do
            buttons[i].Text=action.."   ·   "..names[i]
        end
        user.Text="Pisa al rival y atrapa su huevo"
        footer.Text="El huevo te da su poder"
    end
    -- Build once. Only row contents and layout change between pages.
    for i=1,6 do
        local b=box(panel,"TextButton",0,0,352,44)
        buttons[i]=b
        round(b,12)
        b.Font=Enum.Font.GothamBold
        b.Selectable=false
        b.AutoButtonColor=false
        local edge=Instance.new("UIStroke",b)
        edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        edge.Thickness=2
        edge.Color=white
        b.MouseEnter:Connect(function()
            if User.PreferredInput==Enum.PreferredInput.KeyboardAndMouse and rows[i] and rows[i][2] then selected=i;draw() end
        end)
        b.Activated:Connect(function() activate(i) end)
        if i>2 then continue end
        arrows[i]={}
        for _,step in {-1,1} do
            local arrow=box(panel,"TextButton",0,0,45,44)
            arrow.Text=if step<0 then "◀" else "▶"
            arrow.Font=Enum.Font.GothamBold
            arrow.TextSize=20
            arrow.TextColor3=mint
            arrow.BackgroundColor3=navy
            arrow.BackgroundTransparency=.04
            arrow.Selectable=false
            round(arrow,12)
            arrow.Activated:Connect(function() if page=="nest" then activate(i,step) end end)
            table.insert(arrows[i],arrow)
        end
    end
    show=function(mode,focus)
        clear()
        state.preview=nil
        fromSettings=mode=="help" and page=="settings"
        page,selected=mode,focus or 1
        state.open=true
        ui.Enabled=false
        shade.Visible=true
        footer.TextSize=15
        heading.Text=if mode=="home" then "EGGBOUND" elseif mode=="help" then "Cómo jugar" else "Ajustes"
        summary.Visible=mode=="home" or mode=="nest"
        finds.Visible=summary.Visible
        user.Text=if mode=="home" then greeting
            elseif state.title then "ISLA CORONA    /    "..player.DisplayName else "La partida sigue en curso"
        if mode=="home" then
            rows={{playText,close},{"Mi nido",function() show("nest") end},{"Cómo jugar",function() show("help") end},{"Ajustes",function() show("settings") end}}
        elseif mode=="nest" then
            heading.Text="Mi nido"
            state.preview={site=owner.site,decor=owner.decor}
            explain()
            rows={
                {"Terreno",cycleSite,function() return siteName(state.preview.site) end},
                {"Adorno",cycleDecor,function() return ornaments[state.preview.decor] end},
                {"Aplicar",apply},{"Volver sin cambios",back},
            }
        elseif mode=="help" then
            rows={{},{},{},{},{},{"Volver",back}}
            selected=6
        else
            rows={
                {"Música",function(step) mix.restore((index(mix.level())-(step or 1))%3) end,function() return volume(mix.level()) end},
                {"Efectos",function(step)
                    effects.Volume=({0,.35,1})[(index(effects.Volume)-(step or 1))%3+1]
                end,function() return volume(effects.Volume) end},
                {"Vibración",function() state.rumble=not state.rumble end,function() return sy(state.rumble) end},
                {"Cámara automática",function() state.auto=not state.auto end,function() return sy(state.auto) end},
                {"Cómo jugar",function() show("help") end},
                {if state.title then "Volver" else "Continuar",back},
            }
        end
        for i,b in buttons do
            local row=rows[i]
            b.Visible=row~=nil
            if not row then continue end
            b.Active=row[2]~=nil
            b.TextSize=if mode=="home" and i==1 then 23 elseif mode=="help" or mode=="nest" then 16 else 18
            b.Text=if row[3] and mode=="nest" then row[3]() else (row[1] or "")..(if row[3] then "    ·    "..row[3]() else "")
        end
        resize()
        controls()
        if mode=="home" and owner then state.profile(owner) end
        draw()
    end
    function state.settings()
        if not state.restored then return end
        if not state.open then show("settings")
        elseif page=="settings" or page=="help" then back()
        elseif page=="home" then homeFocus=selected;show("settings") end
    end
    User:GetPropertyChangedSignal("PreferredInput"):Connect(controls)
    local function nav(_,phase,input)
        local k=input.KeyCode
        local toggle=k==key.Tab or k==key.ButtonY
        if Gui.MenuIsOpen or User:GetFocusedTextBox() or (not state.open and not toggle) then return Enum.ContextActionResult.Pass end
        if phase==Enum.UserInputState.Begin then
            if state.preview and state.preview.sent then return Enum.ContextActionResult.Sink end
            if k==key.ButtonY and not state.open and state.accept and state.accept() then return Enum.ContextActionResult.Sink end
            if k==key.Left or k==key.Right or k==key.DPadLeft or k==key.DPadRight then
                if (page=="nest" and selected<=2) or (page=="settings" and selected<=4) then
                    activate(selected,if k==key.Left or k==key.DPadLeft then -1 else 1)
                end
            elseif toggle then state.settings()
            elseif k==key.ButtonB or k==key.Backspace then
                if page~="home" then back() end
            elseif k==key.Return or k==key.ButtonA then activate(selected)
            elseif page~="help" then
                local up=k==key.Up or k==key.DPadUp
                selected=(selected-1+(if up then -1 else 1))%#rows+1
                draw()
            end
        end
        return Enum.ContextActionResult.Sink
    end
    Actions:BindActionAtPriority("EggboundMenu",nav,false,Enum.ContextActionPriority.High.Value+10,
        key.Up,key.Down,key.Left,key.Right,key.Return,key.Backspace,key.Tab,key.DPadUp,key.DPadDown,key.DPadLeft,key.DPadRight,key.ButtonA,key.ButtonB,key.ButtonY)
    show("home")
    return state
end
