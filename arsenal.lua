-- Garands and Sturmzug. Only roll new equipment after the game finishes the spawn.
local A={}
local function settings() return QM.settings and QM.settings.garands_and_sturmzug or {} end
local function chance(v)
    return v>=100 or v>0 and randNbr(100)<=v
end
local function weak() return setmetatable({},{__mode="k"}) end
local function living(d)
    return d and d.dead~=1 and d.state~="dead" and (d.health or 0)>10 and (d.onFire or 0)<=0
end
local function germanMode()
    return germanSide and germanSide.active and germanSide.active()
end
local function isGerman(d)
    if d.gsRogue then return true end
    if d.gsYank then return false end
    return (d.faction=="axis") ~= (not not germanMode())
end

-- QuarterMaster draws the side view muzzle-left, and the overhead view
-- muzzle-down. The two views have different scales and different origins.
-- Keep each grip fixed when a bayonet is added or removed.
local function picture(base,walther,blade,top)
    local g=love.graphics
    local w,h=100,100
    if base and base.getDimensions then w,h=base:getDimensions() end
    local c=g.newCanvas(w,h)
    g.push("all");g.setCanvas(c);g.origin();g.setShader();g.setScissor();g.setStencilTest()
    g.setBlendMode("alpha");g.clear(0,0,0,0)
    local function tone(n) g.setColor(math.floor(n/65536)/255,math.floor(n/256)%256/255,n%256/255,1) end
    local function rect(col,x,y,a,b) tone(col);g.rectangle("fill",x,y,a,b) end
    local function poly(col,...) tone(col);g.polygon("fill",...) end
    local black,steel,light=0x100f0b,0x414344,0x97988d
    local wood,tan=walther and 0x654733 or 0x7b4930,walther and 0xa6835f or 0xbb8250
    g.translate(math.floor(w/2),math.floor(h/2))
    if top then
        -- Offset to the firing shoulder. Stock 11 px behind the pivot,
        -- muzzle 27 px ahead. A fixed blade extends only the forward end.
        local z=math.min(1,w/24,h/76)
        g.scale(z,z);g.translate(walther and -6 or -5,-11)
        rect(black,-3,0,6,11);rect(wood,-2,1,4,9);rect(tan,-2,2,1,7)
        rect(black,-2,9,4,7);rect(wood,-1,10,2,5)
        rect(black,-3,13,6,19);rect(wood,-2,15,4,16);rect(tan,-2,22,1,8)
        rect(black,-3,12,6,10);rect(steel,-2,13,4,8);rect(light,-2,14,1,6)
        rect(black,0,15,1,5);rect(black,2,15,2,3)
        rect(black,-3,25,6,1);rect(black,-3,30,6,2)
        rect(black,-2,32,4,6);rect(steel,-1,32,2,5)
        if walther then
            rect(black,-3,32,6,6);rect(steel,-2,33,4,4);rect(light,-2,33,1,4)
        end
        rect(black,-3,35,6,1)
        if blade then
            rect(black,-3,37,6,2);rect(black,-1,38,3,7)
            rect(light,0,39,1,6);rect(black,0,45,1,2)
        end
    else
        -- Side grip in the 100 px frame is x=72 (M1), x=70 (G41).
        -- Reserve room ahead of the front sight, including on smaller canvases.
        local z=math.min(1,w/100,h/26)
        g.scale(-z,z);g.translate(-40,walther and 1 or 0)
        rect(black,55,-3,20,4);rect(steel,57,-2,17,1)
        poly(black,0,-3,17,-3,23,-6,60,-5,60,2,23,3,16,7,12,5,2,10,0,10)
        poly(wood,2,-1,18,-1,24,-4,59,-3,59,1,22,1,16,5,12,3,2,8)
        rect(tan,3,0,12,1);rect(tan,4,4,3,1);rect(tan,40,-2,17,1)
        rect(black,18,2,9,4);rect(wood,19,2,6,2);rect(black,23,1,1,3)
        if walther then rect(black,27,2,9,7);rect(steel,28,2,7,6);rect(light,29,3,1,3) end
        rect(black,21,-6,16,5);rect(steel,22,-5,14,3);rect(light,23,-5,8,1)
        rect(black,20,-8,4,3);rect(black,36,-7,3,4)
        rect(black,45,-5,2,7);rect(black,58,-5,3,7);rect(steel,59,-4,1,5)
        rect(black,69,-6,2,4);rect(black,68,-5,4,2)
        if walther then
            rect(black,63,-3,12,5);rect(steel,64,-2,10,2);rect(light,64,-2,8,1)
        else
            rect(black,60,0,11,2);rect(steel,61,0,9,1)
        end
        if blade then
            rect(black,61,1,13,4);rect(steel,62,2,9,1);rect(black,72,-2,2,8)
            poly(black,74,1,85,1,89,2,84,5,74,5)
            poly(light,74,2,87,2,83,4,74,4);rect(0xe3debe,74,2,10,1)
        end
    end
    g.pop()
    local data=c:newImageData();local im=g.newImage(data)
    data:release();c:release();return im
end
local ready=false
function A.art()
    if ready or not (love and love.graphics and love.graphics.newCanvas) then return end
    top_g41w=picture(top_g43,true,false,true);side_g41w=picture(side_g43,true,false,false)
    top_g41wb=picture(top_g43,true,true,true);side_g41wb=picture(side_g43,true,true,false)
    top_m1bay=picture(top_m1,false,true,true);side_m1bay=picture(side_m1,false,true,false)
    weaponText_g41w="Gewehr 41 (Walther) • 10 rounds"
    weaponText_g41wb="Gewehr 41 (Walther) • fixed bayonet"
    weaponText_m1bay="M1 Garand • fixed bayonet"
    ready=true
end

local bases={g41w="g43",g41wb="g43",m1bay="m1"}
local blades={m1bay=true,g41wb=true}
local function automatic(w)
    local o=settings()
    return (w.tag=="t20" and o.t20~=false) or (w.tag=="fg42" and o.fg42~=false)
end
local function tune(w)
    local auto=automatic(w)
    if auto and not w.gsBurst then
        w.gsAction,w.gsRate,w.gsDelay=w.action,w.rof,w.rofTime
        w.action,w.rof,w.rofTime,w.gsBurst="auto",3,0.11,true
    elseif not auto and w.gsBurst then
        w.action,w.rof,w.rofTime=w.gsAction,w.gsRate,w.gsDelay
        w.gsAction,w.gsRate,w.gsDelay,w.gsBurst=nil,nil,nil,nil
    end
    if blades[w.tag] and type(w.recoil)=="number" then
        w.gsRecoil=w.gsRecoil or w.recoil
        w.recoil=settings().handling==false and w.gsRecoil or math.floor(w.gsRecoil*.92+.5)
    end
end
local function configure(w,tag)
    if bases[tag] then
        A.art();w.tag=tag
        if tag=="m1bay" then w.name="M1 Garand / bayonet"
        else
            w.name="Gewehr 41 (Walther)"..(tag=="g41wb" and " / bayonet" or "")
            w.class,w.action,w.maxAmmo,w.ammo="", "semi",10,10
            w.damage,w.range,w.rof,w.bulk,w.recoil,w.jam=105,410,4,11.7,18,13
        end
    end
    tune(w)
end
local make=weaponCreator
if make then
    function weaponCreator(w,tag,...)
        if type(w)~="table" then return make(w,tag,...) end
        w.gsBurst,w.gsRecoil,w.gsAction,w.gsRate,w.gsDelay=nil,nil,nil,nil,nil
        w.gsIssued=nil
        local function finish(...)
            configure(w,tag)
            return ...
        end
        return finish(make(w,bases[tag] or tag,...))
    end
end
function A.sturm(r)
    if r<=60 then return "stg44" elseif r<=80 then return "g43"
    elseif r<=90 then return "k98" elseif r<=95 then return "mp40" end
    return "mg42"
end
local function variant(w)
    local o=settings()
    if w.tag=="g43" and o.walther~=false and chance(o.g41_rate or 10) then
        configure(w,o.g41_blade==false and "g41w" or "g41wb")
    elseif w.tag=="m1" and chance(o.m1_blade or 20) then configure(w,"m1bay")
    else tune(w) end
    w.gsIssued=w.tag
end
local function valid(d)
    return type(d)=="table" and type(d.weapon)=="table" and type(d.weapon.tag)=="string"
        and not d.qmUnit and (d.faction=="allied" or d.faction=="axis")
        and not (QMFactions and QMFactions.get and QMFactions.get(d.faction))
end
function A.issue(d,kind)
    if kind=="corpse" or not valid(d) or d.dead==1 or d.gsArsenal then return end
    local o=settings()
    local de=isGerman(d)
    local w=d.weapon
    if germanMode() and germanSide.rearm and not d.gsYank and not d.gsRogue
        and (o.sturmzug~=false or o.garands~=false or o.walther~=false or (o.m1_blade or 20)>0) then
        germanSide.rearm(d)
        w=d.weapon
    end
    local vg=de and (d.gsGroup=="vg" or d.tag=="vg" or d.tag=="gsVg" or d.gsRogue=="vg")
    if vg and o.sturmzug~=false then
        weaponCreator(w,A.sturm(randNbr(100)))
    elseif not de and w.tag=="springfield" and o.garands~=false and d.spec~="sniper"
        and d.tag~="french" and not d.gsUsCommando and not chance(o.springfield or 2) then
        weaponCreator(w,"m1")
    end
    if w.gsIssued~=w.tag then variant(w) end
    d.gsArsenal=true
    d.gsBaseHTH=d.hthDamage
end

-- Set the final count after the native roll, only on enabled select-fire rifles.
function A.burst(d)
    local w=d and d.weapon
    if w and automatic(w) then
        d.currentROF=math.min(math.max(0,w.ammo or 3),1+randNbr(2))
    end
end
local function knife(d)
    if d.knife==true or d.knife==1 or d.hasKnife==true or d.hasKnife==1 or d.combatKnife==1 then return true end
    for _,k in ipairs({"gear","equipment","inventory","items","loot","buff"}) do
        local list=d[k]
        if type(list)=="table" then
            for id,item in pairs(list) do
                local key=type(item)=="table" and (item.tag or item.name or item.buffType) or item
                if (type(key)=="string" and key:lower():find("knife",1,true))
                    or (type(id)=="string" and id:lower():find("knife",1,true) and item and item~=0) then return true end
            end
        end
    end
    return d.gsBaseHTH and d.hthDamage and d.hthDamage>d.gsBaseHTH
end
function A.melee(_,amount,src)
    local d=src and src.by
    if src and src.kind=="melee" and d and d.weapon and blades[d.weapon.tag] and amount>0 then
        local o=settings()
        if o.knife==false and knife(d) then return end
        return amount+(o.blade_damage or 15)
    end
end

-- Fire the native weapon. Keep cover, aim and orders, consume actual rounds
-- and let the engine handle hits, suppression, jams and deaths.
local state=weak()
local function returning(d) return d and state[d] and state[d].firing end
function A.accuracy(d,target,base)
    if not d or type(base)~="number" then return base end
    local o=settings()
    if d.weapon and blades[d.weapon.tag] and o.handling~=false then base=base*.96 end
    local s=target and state[target]
    if s and s.exposed>0 and o.exposure~=false then base=base+8 end
    if returning(d) then
        local morale=math.min(100,math.max(0,tonumber(d.morale) or 30))
        base=math.min(18,base*(.15+.002*morale))
    end
    return base
end
local function pinned(d)
    return ((tonumber(d.pinned) or 0)>0 or d.pinned==true or d.state=="pinned" or d.state=="pinCover")
        and not (d.state or ""):match("^reload") and not (d.state or ""):match("^unjam")
end
local function find(d)
    local i,enemy
    local reach=math.min((d.weapon.range or 400)*4,d.detectRange or 1200)
    local best=reach*reach
    for j,e in ipairs(player.deployedTroops) do
        if e==d then i=j
        elseif e.id and e.faction~=d.faction and (e.faction=="allied" or e.faction=="axis")
            and living(e) and e.x and e.y then
            local distance=(d.x-e.x)^2+(d.y-e.y)^2
            if distance<best and distance>24^2 and (not los2 or los2(d,e)) then enemy,best=e,distance end
        end
    end
    return i,enemy
end
function A.willing(d)
    local m=math.min(100,math.max(0,d.morale or 30))
    local unit=isGerman(d) and (d.gsRogue or d.gsGroup or d.tag)
    if unit=="french" and germanMode() and d.faction=="allied" then unit="volks" end
    local v=unit=="ss" and 19 or unit=="volks" and -16 or 0
    return math.min(85,math.max(2,math.floor(m*.65)+v))
end
function A.step(d,dt)
    if not valid(d) or not living(d) then return end
    local w=d.weapon
    if d.gsArsenal and w.gsIssued~=w.tag then variant(w)
    elseif w.tag=="fg42" or w.tag=="t20" or blades[w.tag] then tune(w) end
    local s=state[d]
    if s then s.exposed=math.max(0,s.exposed-dt) end
    if not pinned(d) or settings().return_fire==false or not d.x or not d.y or not weaponFiring
        or w.class=="atRifle" or (w.ammo or 0)<1 or (__qm_wk_can_fire and not __qm_wk_can_fire(d)) or w.jammed==1 or w.jammed==true
        or d.jammed==1 or (d.vehicleTarget or 0)~=0 or (d.aim or 0)==1 then
        if s then s.rounds=0;s.wait=1 end
        return
    end
    if not s then s={wait=.7,rounds=0,exposed=0};state[d]=s end
    s.wait=s.wait-dt
    if s.wait>0 then return end
    if s.rounds==0 then
        s.wait=1.8
        if not chance(A.willing(d)) then return end
        s.rounds=w.action=="auto" and (1+randNbr(2)) or 1
    end
    local i,e=find(d)
    if not i or not e then s.rounds=0;s.wait=1;return end
    local target,veh,aim,rot,rof,pose,timer=d.targetPointer,d.vehicleTarget,d.aim,d.rotation,d.currentROF,d.state,d.stateTimer
    d.targetPointer,d.vehicleTarget,d.aim,d.currentROF=e.id,0,1,1
    d.rotation=(math.atan2 or math.atan)(d.y-e.y,d.x-e.x)+math.pi/2
    s.firing=true
    local ok,err=pcall(weaponFiring,i)
    s.firing=false
    d.targetPointer,d.vehicleTarget,d.aim,d.rotation,d.currentROF=target,veh,aim,rot,rof
    if living(d) and not (d.state or ""):match("^reload") and not (d.state or ""):match("^unjam") then d.state,d.stateTimer=pose,timer end
    if not ok then s.rounds=0;s.wait=5;print("[Garands and Sturmzug] "..tostring(err));return end
    s.exposed=1.2
    if settings().exposure~=false then d.flagged=math.max(tonumber(d.flagged) or 0,1.2) end
    s.rounds=s.rounds-1
    s.wait=s.rounds>0 and math.max(.11,tonumber(w.rofTime) or .12) or 2.1
end
-- Replacements can be created in a dead soldier's already-marked slot.
-- Clear only our private equipment and suppression fields. QM's normal
-- spawn pass and the fallback both use the once-per-recruit issue guard.
if type(createAlliedSoldier)=="function" and QM.Events.after then
    local recruit=createAlliedSoldier
    function createAlliedSoldier(d,...)
        if type(d)=="table" then
            state[d]=nil
            d.gsArsenal,d.gsBaseHTH,d.gsKugelChecked=nil,nil,nil
            d.gsKugelStock,d.gsKugelLoot,d.gsEggStock,d.gsEggLoot=nil,nil,nil,nil
            if d.qmSpawned then
                QM.Events.after(0,function()
                    A.issue(d,"soldier")
                    if A.fragments then A.fragments.issue(d,"soldier") end
                end,"garands_and_sturmzug")
            end
        end
        return recruit(d,...)
    end
end
QM.Events.on("soldier_spawned",A.issue,"garands_and_sturmzug")
QM.Events.on("game_loaded",A.art,"garands_and_sturmzug")
QM.Events.on("battle_start",A.art,"garands_and_sturmzug")
QM.Damage.on(A.melee,"garands_and_sturmzug")
QM.AI.on({},A.step,12)
return A
