local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Sim = require(ReplicatedStorage.Eggbound.Simulation)
Sim.configure(require(ReplicatedStorage.Eggbound.Routes))
local layout=Random.new():NextInteger(0,63)
Sim.layout(layout)
local FlightState=require(ReplicatedStorage.Eggbound.FlightState)
local pack=FlightState.new(Sim)
local bot=require(script.Parent.Bots).new(Sim)
local world=require(ReplicatedStorage.Eggbound.Meadow).new(Sim)
local coronation=require(ReplicatedStorage.Eggbound.Coronation).new(Sim)
local signal=0
Players.CharacterAutoLoads = false
local store
if not RunService:IsStudio() and game.GameId~=0 then
    store=game:GetService("DataStoreService"):GetDataStore("EggboundHome_v1")
end
local function token()
    return game:GetService("HttpService"):GenerateGUID(false)
end
local loadProfile,closeProfile,shutdown=require(script.Parent.Profiles).start(store,token,task,warn)
game:BindToClose(shutdown)

local remote = Instance.new("RemoteEvent")
remote.Name = "Flight"
remote:SetAttribute("Layout",layout)
local actors, controls, last, budgets = {}, {}, {}, {}
local clients={}
for i=1,4 do actors[i] = Sim.new(i,0) end
local function neutral()
    return {x=0,z=0}
end
local function restoreHome(a)
    Sim.assignHome(actors,a,true)
end
local function enter(player)
    local id=player.UserId
    if controls[id] then return end
    for i,a in actors do
        if a.id==0 then
            actors[i]=Sim.new(i,id)
            clients[id]={player=player,actor=actors[i],cache={},lastEdit=0}
            Sim.assignHome(actors,actors[i],false)
            loadProfile(actors[i],restoreHome)
            controls[id]=neutral()
            last[id]=os.clock()
            budgets[id]=6
            return
        end
    end
    player:Kick("Esta prueba admite hasta cuatro jugadores.")
end
Players.PlayerAdded:Connect(enter)
Players.PlayerRemoving:Connect(function(player)
    local id=player.UserId
    local client=clients[id]
    if not client or client.player~=player then return end
    local a=client.actor
    closeProfile(a)
    actors[a.i]=Sim.new(a.i,0)
    world.goals[a.i]=nil
    controls[id],last[id],budgets[id]=nil,nil,nil
    clients[id]=nil
end)
for _,player in Players:GetPlayers() do enter(player) end

local profile=Instance.new("RemoteEvent")
profile.Name="Profile"
profile.OnServerEvent:Connect(function(player,prefs,value,decor)
    local client=clients[player.UserId]
    if not client or client.player~=player then return end
    if prefs==nil then client.listening=true;return end
    local a=client.actor
    if prefs=="nest" then
        if os.clock()-(client.lastHome or -1)<.25 then return end
        client.lastHome=os.clock()
        profile:FireClient(player,Sim.chooseHome(actors,a,value,decor))
        return
    end
    if a.profileState~="ready" or os.clock()-client.lastEdit<.1 then return end
    local learned=value
    if type(prefs)~="number" or prefs%1~=0 or prefs<0 or prefs>35 then return end
    if type(learned)~="number" or learned%1~=0 or learned<0 or learned>255 then return end
    client.lastEdit=os.clock()
    a.prefs=prefs
    a.learned=bit32.bor(a.learned,learned)
end)
profile.Parent=ReplicatedStorage

-- Accept intentions only. Positions, hit results and rewards never come from a client.
remote.OnServerEvent:Connect(function(player,x,z,tap,hold,dive,run,use,seq,build,accept)
    local id=player.UserId
    local state=controls[id]
    local client=clients[id]
    if not state or not client or client.player~=player or budgets[id]<1 or client.actor.profileState~="ready" then return end
    budgets[id]-=1
    if type(x)~="number" or type(z)~="number" or not (x*x+z*z<=1.01) then return end
    if type(seq)~="number" or not (seq>=0 and seq<2^31 and seq%1==0) then return end
    -- The title screen sends no movement. Start on the first validated input.
    client.actor.started=true
    if type(accept)=="number" and accept~=0 and accept%1==0 then state.accept=accept end
    state.seq=seq
    state.x,state.z=x,z
    state.tap=state.tap or tap==true
    state.hold=hold==true
    state.dive=dive==true
    state.run=run==true
    state.build=build==true
    state.use=state.use or use==true
    last[id]=os.clock()
end)
remote.Parent=ReplicatedStorage

local carry,tick=0,0
RunService.Heartbeat:Connect(function(dt)
    local now=os.clock()
    for id,input in controls do
        budgets[id]=math.min(6,budgets[id]+dt*45)
        if now-last[id]>.35 and (input.build or input.run or input.hold or input.dive or input.x~=0 or input.z~=0) then
            controls[id]=neutral()
        end
    end
    carry+=math.min(dt,.25)
    local send=false
    while carry>=Sim.dt do
        carry-=Sim.dt
        tick+=1
        Sim.step(actors,controls,tick,world,bot)
        local nextSignal=coronation(actors,tick)
        if nextSignal~=signal then
            signal=nextSignal
            remote:SetAttribute("Harvest",signal)
        end
        if tick%3==0 then send=true end
    end
    if send and next(controls) then
        for _,a in actors do
            local input=controls[a.id]
            if input and input.seq then a.ack=input.seq end
        end
        local public=pack(actors)
        local stops=if next(world.stops) then world.stops else nil
        for _,client in clients do
            if client.listening then
                local a=client.actor
                remote:FireClient(client.player,public,tick,world:maskFor(a),stops,FlightState.changes(a,client.cache))
            end
        end
    end
end)
