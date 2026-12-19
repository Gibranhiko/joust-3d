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
        NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.32,.21),
        NumberSequenceKeypoint.new(.70,1),NumberSequenceKeypoint.new(1,1)})
    local panel=box(shade,"Frame",0,0,380,432)
    panel.AnchorPoint=Vector2.new(0,.5)
    panel.Position=UDim2.fromScale(.063,.5)
    local scale=Instance.new("UIScale",panel)
    local function resize()
        local s=screen.AbsoluteSize
        scale.Scale=math.clamp(math.min(s.Y/461,s.X/850),.48,1.35)
    end
    screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()
    text(panel,4,5,340,24,"★   I S L A   C O R O N A",16,gold)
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
    local buttons,rows={},{}
    local page,selected="home",1
    local show
    local owner,riders
    local lanes={"Oeste","Centro oeste","Centro este","Este"}
    local ornaments={[0]="Sin adorno","Girasol","Farol","Estrella"}
    local function siteName(id)
        return (if id<=4 then "Jardín" else "Costa").." "..lanes[(id-1)%4+1]
    end
    local function explain()
        local draft=state.preview
        user.Text=if owner.favorite~=owner.site then "Tienes un terreno temporal" else "Elige tu rincón de la isla"
        summary.Text=if draft.site==owner.favorite then "Tu terreno favorito" elseif draft.site==owner.site
            then "Conservas tu favorito · "..siteName(owner.favorite) else "Será tu nuevo favorito"
        finds.Text=if owner.nest<2 then "Farol · Construye el nivel 2" elseif not sim.hasDecor(owner,3)
            then "Estrella · Encuentra el cristal ancestral" else "Todos los adornos disponibles"
    end
    local function cycleSite(step)
        local draft=state.preview
        repeat draft.site=(draft.site-1+(step or 1))%#sim.sites+1
        until sim.available(riders,owner,draft.site)
        explain()
    end
    local function cycleDecor(step)
        local draft=state.preview
        repeat draft.decor=(draft.decor+(step or 1))%4 until sim.hasDecor(owner,draft.decor)
        explain()
    end
    local function apply()
        local draft=state.preview
        if not state.ready or not draft then return end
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
            buttons[1].Text="Terreno    ·    "..siteName(a.site)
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
        playText=messages[a.profileState] or "Jugar    ▶"
        status.Text=messages[a.profileState] or ""
        status.Visible=not state.title and not state.ready
        if not state.title or page=="nest" then return end
        if state.ready and a.returning then
            greeting="¡De vuelta, "..player.DisplayName.."!"
            summary.Text=string.format("%d pts totales   ·   Nido %d   ·   Récord ×%d",a.history,a.nest,a.best)
            local count=0
            for i=0,2 do count+=bit32.extract(a.discovered,i) end
            finds.Text="Poderes "..count.."/3    ·    "..(if bit32.btest(a.discovered,8) then "Cristal ancestral ✓" else "Cristal por descubrir")
        elseif state.ready then
            summary.Text="Tu aventura empieza en el jardín"
            finds.Text="Explora y suma 100 puntos para mejorar tu nido."
        end
        if page=="home" then
            user.Text=greeting
            buttons[1].Text=playText
            buttons[1].TextSize=if state.ready then 25 else 17
            buttons[2].Text=if state.ready and a.favorite~=a.site then "Mi nido  ·  Terreno temporal" else "Mi nido"
        end
    end
    local function draw()
        for i,b in buttons do
            local on=i==selected
            b.BackgroundColor3=if on then gold else navy
            b.BackgroundTransparency=if on then 0 else .12
            b.TextColor3=if on then navy else white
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
        if state.title then show("home") else close() end
    end
    local function activate(i,step)
        if not state.open or not rows[i] then return end
        if state.preview and state.preview.sent then return end
        if not state.ready and page=="home" and i==2 then return end
        if not state.restored and ((page=="home" and i==4) or (page=="settings" and i<5)) then return end
        local row=rows[i]
        row[2](step)
        if row[3] then buttons[i].Text=row[1].."    ·    "..row[3]() end
    end
    local function controls()
        local mode=User.PreferredInput
        local pad=mode==Enum.PreferredInput.Gamepad
        local touch=mode==Enum.PreferredInput.Touch
        footer.Text=if pad then "Cruceta para elegir    ·    A aceptar    B volver"
            elseif touch then "Toca una opción" else "↑ ↓   Elegir      Enter   Aceptar      Tab   Ajustes"
        if page=="nest" then
            footer.Text=if touch then "Toca el terreno o el adorno para cambiarlo"
                elseif pad then "◀ ▶ Cambiar    ·    A Elegir    ·    B Volver" else "← → Cambiar    ·    Enter para elegir"
        end
        if page~="help" then return end
        local names=if touch then {"Palanca al borde","Aletear","Picada","Poder","Arrastrar"}
            elseif pad then {"Palanca + RB","A / RT","B / LT","X","Palanca der."}
            else {"WASD + Shift","Espacio","Shift en aire","F","Ratón der."}
        for i,action in {"Correr","Volar / brincar","Caer al rival","Poder / nido","Girar cámara"} do
            buttons[i].Text=action.."    ·    "..names[i]
        end
        footer.Text=if touch then "Desde arriba, toca al rival entre las marcas." else "Pisa al rival y atrapa el huevo para robar su poder."
        footer.TextSize=14
    end
    show=function(mode)
        clear()
        state.preview=nil
        page,selected=mode,1
        state.open=true
        ui.Enabled=false
        shade.Visible=true
        footer.TextSize=15
        for _,b in buttons do b:Destroy() end
        table.clear(buttons)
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
                {"Aplicar",apply},{"Volver",back},
            }
        elseif mode=="help" then
            rows={{},{},{},{},{},{"Volver",back}}
            selected=6
        else
            rows={
                {"Música",mix.cycle,function() return volume(mix.level()) end},
                {"Efectos",function()
                    local v=effects.Volume
                    effects.Volume=if v>.5 then .35 elseif v>0 then 0 else 1
                end,function() return volume(effects.Volume) end},
                {"Vibración",function() state.rumble=not state.rumble end,function() return sy(state.rumble) end},
                {"Cámara automática",function() state.auto=not state.auto end,function() return sy(state.auto) end},
                {if state.title then "Volver" else "Continuar",back},
            }
        end
        local step=if mode=="help" then 42 else 50
        for i,row in rows do
            local b=box(panel,"TextButton",3,143+(i-1)*step,352,step-7)
            buttons[i]=b
            round(b,13)
            b.Font=Enum.Font.GothamBold
            b.TextSize=if mode=="home" and i==1 then 25 elseif mode=="help" or mode=="nest" then 17 else 19
            b.Text=(row[1] or "")..(if row[3] then "    ·    "..row[3]() else "")
            b.Selectable=false
            b.AutoButtonColor=false
            if row[2] then
                b.MouseEnter:Connect(function() selected=i;draw() end)
                b.Activated:Connect(function() activate(i) end)
            end
        end
        controls()
        if mode=="home" and owner then state.profile(owner) end
        draw()
    end
    function state.settings()
        if not state.restored then return end
        if not state.open then show("settings") elseif page=="settings" then back() else show("settings") end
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
                if page=="nest" and selected<=2 then activate(selected,if k==key.Left or k==key.DPadLeft then -1 else 1) end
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
