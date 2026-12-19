-- Shared geometry in studs. Positive height always means a playable landing.
local Routes={
    coast=260, sea=-9.5, limit=680,
    island={x=526,z=0,r=125},
    gate={x=427,z=-12,y=0,h=8,r=3.4},
    hills={
        {-30,193,12,3},{32,194,12,4},{-84,167,23,9},{76,174,19,7},
        {-107,-156,46,21},{-62,-180,31,13},{97,-151,42,23},
        {461,51,28,11},{532,71,37,20},{592,51,29,13},{525,-88,27,15},
    },
    pools={
        {x=506,z=2,r=18,kind="water"},{x=552,z=-29,r=15,kind="water"},
        {x=186,z=0,r=10,kind="water"},
        {x=-198,z=-48,r=34,kind="lava"},
        {x=0,z=-209,r=10,kind="water"},
        {x=36,z=-231,r=11,kind="water"},
    },
    pads={},
    -- Cave blocks use min/max corners. Roof slabs also serve as exterior floors.
    blocks={
        -- Island cavern. The two arms meet at the lake, with a northern ledge.
        {476,480,-56,43,0,19},{480,605,-56,-52,0,19},
        {480,499,39,43,0,19},{513,532,39,43,0,19},
        {528,532,-9,39,0,19},{532,605,-9,-5,0,19},
        {601,605,-52,-36,0,19},{601,605,-24,-9,0,19},
        {480,528,-52,39,16,19},{528,601,-52,-9,16,19},
        {514,519,-37,-9,0,16},{573,578,-52,-24,0,16},
        {-15,-13,-246,-185,0,15},{-13,73,-246,-243,0,15},
        {13,16,-216,-185,0,15},{16,73,-219,-216,0,15},
        {-13,-5,-189,-185,0,15},{5,13,-189,-185,0,15},
        {-13,13,-243,-185,12,15},{13,73,-243,-219,12,15},
        {14,18,-243,-230,0,12},{51,55,-232,-219,0,12},
        {70,73,-243,-236,0,15},{70,73,-226,-219,0,15},
    },
    currents={{x=272,z=0},{x=313,z=0},{x=355,z=0},{x=389,z=0},{x=-198,z=-48}},
}
local function add(kind,x,y,z,r)
    table.insert(Routes.pads,{route=kind,x=x,y=y,z=z,r=r})
end
for i,z in {0,10,-5,-13,4,11} do
    add("sky",258+i*21,2+i*2,z,if i==1 or i==6 then 8 else 6.5)
end
add("sky",402,7,1,6)
for _,p in {{501,3,15},{510,5,5},{502,6,-6},{507,4,-16},{540,3,-27},{551,6,-34},{562,4,-27},
    {464,5,-6},{456,10,-22},{464,15,-40},{480,22,-58},{498,29,-59},{515,36,-64},{534,42,-65},
    {-159,5,29},{-174,10,15},{-182,14,-3},{-169,18,-20},{-150,22,-28}} do
    add(if p[1]<0 then "forest" elseif p[1]>=500 and p[2]<10 then "lake" else "peak",p[1],p[2],p[3],4.8)
end
for i,x in {-196,-205,-193,-202,-195} do
    add("lava",x,({4,6,8,6,4})[i],-12-i*12,5.4)
end
add("cave",-3,3,-205,3.8)
add("cave",3,4,-214,3.8)
add("cave",30,3,-229,4)
add("cave",40,5,-235,4.5)
add("cave",48,4,-237,3.8)
function Routes.land(x,z,margin)
    return x*x+z*z<=(Routes.coast-margin)^2 or (x-Routes.island.x)^2+z*z<=(Routes.island.r-margin)^2
end
function Routes.height(x,z)
    local y=0
    for _,h in Routes.hills do
        local d=(x-h[1])^2+(z-h[2])^2
        if d<h[3]^2 then y=math.max(y,h[4]*(math.sqrt(1-.64*d/h[3]^2)-.6)*2.5) end
    end
    return y
end
function Routes.cave(x,y,z)
    if x>400 then return y<16 and x>=476 and x<=605 and z>=-56 and (z<=-5 or (x<=532 and z<=43)) end
    return y<12 and z<=-185 and z>=-246 and x>=-15 and (x<=16 or (x<=73 and z<=-216))
end
function Routes.risk(x,z,margin)
    if not Routes.land(x,z,margin) then return "water" end
    for _,p in Routes.pools do
        if (x-p.x)^2+(z-p.z)^2<(p.r+margin)^2 then return p.kind end
    end
    return ""
end
function Routes.wind(x,z)
    return (x>262 and x<396 and math.abs(z)<32) or (x+198)^2+(z+48)^2<34^2
end
function Routes.floor(x,y,z,h)
    if not (x>=476 and x<=605 and z>=-56 and z<=43) and (z> -185 or x< -15 or x>73 or z< -246) then return h end
    for _,b in Routes.blocks do
        if y>=b[6]-.01 and x>=b[1] and x<=b[2] and z>=b[3] and z<=b[4] then h=math.max(h,b[6]) end
    end
    return h
end
function Routes.walls(a,old,ht)
    if not (a.x>=475 and a.x<=606 and a.z>=-57 and a.z<=44) and (a.z> -184 or a.x< -16 or a.x>74 or a.z< -247) then return end
    for _,b in Routes.blocks do
        if old>=b[6]-.01 or a.y+ht<=b[5] or a.x<=b[1] or a.x>=b[2] or a.z<=b[3] or a.z>=b[4] then continue end
        if old+ht<=b[5]+.001 and a.vy>0 then
            a.y,a.vy=b[5]-ht,-2
        elseif a.px<=b[1] or a.px>=b[2] then
            a.x,a.vx=if a.px<=b[1] then b[1] else b[2],0
        else
            a.z,a.vz=if a.pz<=b[3] then b[3] else b[4],0
        end
    end
end
return Routes
