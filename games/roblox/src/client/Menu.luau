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
return function(ui,player,mix,effects,clear)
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
        if not state.title then return end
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
    local function activate(i)
        if not state.open or not rows[i] then return end
        if not state.restored and ((page=="home" and i==3) or (page=="settings" and i<5)) then return end
        local row=rows[i]
        row[2]()
        if row[3] then buttons[i].Text=row[1].."    ·    "..row[3]() end
    end
    local function controls()
        local mode=User.PreferredInput
        local pad=mode==Enum.PreferredInput.Gamepad
        local touch=mode==Enum.PreferredInput.Touch
        footer.Text=if pad then "Cruceta para elegir    ·    A aceptar    B volver"
            elseif touch then "Toca una opción" else "↑ ↓   Elegir      Enter   Aceptar      Tab   Ajustes"
        if page~="help" then return end
        local names=if touch then {"Palanca al borde","Aletear","Picada","Poder","Arrastrar"}
            elseif pad then {"Palanca + RB","A / RT","B / LT","X","Palanca der."}
            else {"WASD + Shift","Espacio","Shift en aire","F","Ratón der."}
        for i,action in {"Correr","Volar / brincar","Caer al rival","Poder / nido","Girar cámara"} do
            buttons[i].Text=action.."    ·    "..names[i]
        end
        footer.Text="Pisa al rival y atrapa el huevo para robar su poder."
        footer.TextSize=14
    end
    show=function(mode)
        clear()
        page,selected=mode,1
        state.open=true
        ui.Enabled=false
        shade.Visible=true
        footer.TextSize=15
        for _,b in buttons do b:Destroy() end
        table.clear(buttons)
        heading.Text=if mode=="home" then "EGGBOUND" elseif mode=="help" then "Cómo jugar" else "Ajustes"
        summary.Visible,finds.Visible=mode=="home",mode=="home"
        user.Text=if mode=="home" then greeting
            elseif state.title then "ISLA CORONA    /    "..player.DisplayName else "La partida sigue en curso"
        if mode=="home" then
            rows={{playText,close},{"Cómo jugar",function() show("help") end},{"Ajustes",function() show("settings") end}}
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
        local step=if mode=="home" then 66 elseif mode=="help" then 42 else 50
        for i,row in rows do
            local b=box(panel,"TextButton",3,143+(i-1)*step,352,step-7)
            buttons[i]=b
            round(b,13)
            b.Font=Enum.Font.GothamBold
            b.TextSize=if mode=="home" then 25 elseif mode=="help" then 17 else 19
            b.Text=(row[1] or "")..(if row[3] then "    ·    "..row[3]() else "")
            b.Selectable=false
            b.AutoButtonColor=false
            if row[2] then
                b.MouseEnter:Connect(function() selected=i;draw() end)
                b.Activated:Connect(function() activate(i) end)
            end
        end
        controls()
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
            if k==key.ButtonY and not state.open and state.accept and state.accept() then return Enum.ContextActionResult.Sink end
            if toggle then state.settings()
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
        key.Up,key.Down,key.Return,key.Backspace,key.Tab,key.DPadUp,key.DPadDown,key.ButtonA,key.ButtonB,key.ButtonY)
    show("home")
    return state
end
