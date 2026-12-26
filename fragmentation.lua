-- Garands and Sturmzug | Supplementary fragments. The engine still resolves
-- its normal explosion, fuse, crater, morale, blast and stock fragment damage.
local F={}
local function options() return QM.settings and QM.settings.garands_and_sturmzug or {} end
local function pack(...) return {n=select("#",...),...} end
local unpack=unpack or table.unpack
local function chance(n) return n>=100 or n>0 and randNbr(100)<=n end
local function german(d)
    if d.gsRogue then return true end
    if d.gsYank then return false end
    local flipped=germanSide and germanSide.active and germanSide.active()
    return (d.faction=="axis")~=(not not flipped)
end
local function standing(d)
    return type(d)=="table" and d.dead~=1 and d.state~="dead"
        and type(d.x)=="number" and type(d.y)=="number" and not (d.x==10000 and d.y==10000)
end
local function dist(d,x,y) return math.sqrt((d.x-x)^2+(d.y-y)^2) end
local function clear(x,y,tx,ty)
    if type(los)~="function" then return true end
    local ok,v=pcall(los,x,tx,y,ty)
    return ok and v~=false and v~=0
end
-- Ground entries are rectangles starting at the upper left. Overlapping
-- pieces of one trench count once. Do not inflate the game's cover fields.
function F.cover(s)
    local best=tonumber(s.cover) or 0
    for _,a in ipairs(player.groundType or {}) do
        local c=tonumber(a.cover) or 0
        if c>best and a.x and a.y and s.x>=a.x and s.y>=a.y
            and s.x<=a.x+(a.width or 0) and s.y<=a.y+(a.length or 0) then best=c end
    end
    if best<75 and type(insideBunker)=="function" then
        local ok,inside=pcall(insideBunker,s)
        if ok and (inside==true or inside==1) then best=75 end
    end
    return math.max(0,math.min(100,best))
end

-- Per exposed unit, independent chances with one combined damage call.
local stick={reach=155,checks=2,odds=22,low=1,high=4}
local sleeve={reach=165,checks=4,odds=22,low=1,high=4}
local kugel={reach=190,checks=8,odds=25,low=1,high=4}
local concussion={reach=115,checks=1,odds=10,low=1,high=3}
local artillery={reach=330,checks=6,odds=28,low=6,high=14,heavy=true}
local tiers={mineExplosion=stick,contactExplosion=stick,atGrenadeExplosion=stick,
    rifleGrenadeExplosion=sleeve,faustExplosion=stick,flakExplosion=stick,
    mortarExplosion=artillery,hvyExplosion=artillery,artyExplosion=artillery,bombExplosion=artillery}
local eggID,stickID,mkID="gs_egg39","gs_stick24","gs_mk2"
local mk3ID,kugelID="gs_mk3","gs_kugel"
local profiles={[mk3ID]=concussion,[kugelID]=kugel,[eggID]=sleeve,[mkID]=sleeve,[stickID]=stick}
function F.hitChance(t,r,cover)
    if r>=t.reach then return 0 end
    local reduction=math.min(1,cover*2.5/100)
    return t.odds*(1-r/t.reach)*(1-reduction)
end
local spark="gs_fragment"
if QM.Particles then
    QM.Particles.register(spark,{live=true,
        setup=function(p) p.lifeSpan=.17 end,
        draw=function(p)
            if not p.dx then return end
            local g=love.graphics
            local f=1-(math.max(0,p.lifeSpan)/.17)^2
            local x,y=p.x+p.dx*f,p.y+p.dy*f
            g.push("all")
            g.setColor(.97,.8,.49,.9-f*.54);g.setLineWidth(1)
            g.line(x,y,x-p.dx*.06,y-p.dy*.06)
            g.setColor(.13,.096,.055,.83);g.circle("fill",x,y,1.2)
            g.pop()
        end})
end
local function streak(x,y,dx,dy)
    if QM.Particles then
        local p=QM.Particles.spawn(spark,x,y,0)
        if p then p.dx,p.dy=dx,dy end
    end
end
local function soldier(d,t,r,x,y,who,weapon)
    local cover=F.cover(d)
    local odds=F.hitChance(t,r,cover)
    if odds<=0 or not clear(x,y,d.x,d.y) then return end
    local amount,hits=0,0
    for j=1,t.checks do
        if randNbr(10000)<=odds*100 then
            hits=hits+1
            amount=amount+t.low-1+randNbr(t.high-t.low+1)
        end
    end
    if hits==0 then return end
    amount=amount*math.max(0,1-(tonumber(d.damageResist) or 0)/100)
    if type(brestRibDamage)=="function" then amount=brestRibDamage(d,amount) end
    if d.faction=="allied" and player.gameType==1 and player.learning==1 then amount=amount*.1 end
    local dmg=math.floor(amount+.5)
    if dmg<=0 then return end
    local actual=QM.Damage.deal(d,dmg,{kind="shrapnel",by=who,weapon=weapon,fragments=hits,
        explosion={x=x,y=y,tag=weapon},cover=cover})
    if actual>0 and d.dead~=1 then
        d.noBleed=0
        if type(spawnBlood)=="function" then spawnBlood(d) end
    end
    streak(x,y,d.x-x,d.y-y)
end
-- MnB vehicles face +Y at rotation 0. Compare the hull to the source,
-- never to the direction of a rotating turret. Fragments cannot finish a hull.
function F.facing(v,x,y)
    local r=dist(v,x,y)
    if r<1 or not tonumber(v.rotation) then return "front" end
    local dot=((y-v.y)*math.cos(v.rotation)-(x-v.x)*math.sin(v.rotation))/r
    return dot>=.5 and "front" or dot<=-.5 and "rear" or "side"
end
local function vehicle(v,x,y)
    if not standing(v) or (tonumber(v.health) or 0)<=1 then return end
    local r=dist(v,x,y)
    if r>=artillery.reach then return end
    local side=F.facing(v,x,y)
    if side=="front" or not clear(x,y,v.x,v.y) then return end
    local rear=side=="rear"
    if chance(math.floor((rear and 38 or 24)*(1-r/artillery.reach)+.5)) then
        local damage=randNbr(rear and 4 or 2)
        v.health=math.max(1,v.health-damage)
        streak(x,y,v.x-x,v.y-y)
    end
end

-- One pass after each synchronous explosion. Work from a snapshot so that
-- crew bailing out, death drops or a chain explosion cannot extend the loop.
local function scatter(t,x,y,who,weapon)
    if type(x)~="number" or type(y)~="number" or not player then return end
    local targets={}
    for _,d in ipairs(player.deployedTroops or {}) do
        if standing(d) and (tonumber(d.health) or 0)>10 and dist(d,x,y)<t.reach then
            targets[#targets+1]=d
        end
    end
    for _,d in ipairs(targets) do
        if standing(d) and d.health>10 then soldier(d,t,dist(d,x,y),x,y,who,weapon) end
    end
    if t.heavy then for _,v in ipairs(player.deployedVehicles or {}) do vehicle(v,x,y) end end
    -- Cosmetic debris never consumes the battle's random numbers.
    if QM.Particles then
        for n=1,t.checks+2 do
            local a=n*2.399+x*.29+y*.51
            local len=t.reach*(.32+.43*math.abs(math.sin(a*3.02)))
            local dx,dy=len*math.cos(a),len*math.sin(a)
            if clear(x,y,x+dx,y+dy) then streak(x,y,dx,dy) end
        end
    end
end
local warned={}
local function safe(fn,...)
    local ok,err=pcall(fn,...)
    if not ok and not warned[err] then warned[err]=true;print("[Garands and Sturmzug] "..tostring(err)) end
end
local function explosions(game)
    return function(tag,x,y,dad,...)
        if options().shrapnel==false then return game(tag,x,y,dad,...) end
        local now=QM.Ordnance and QM.Ordnance.now
        local id=now and now.g and player and now.at==#(player.explosions or {})+1 and now.g.id
        local t=profiles[id] or tiers[tag]
        if not t then return game(tag,x,y,dad,...) end
        local r=pack(game(tag,x,y,dad,...))
        local cause=QM.Events.combat and QM.Events.combat.cause
        safe(scatter,t,x,y,type(dad)=="table" and dad or cause and cause.killer,id or tag)
        return unpack(r,1,r.n)
    end
end

-- In-flight silhouettes have their own pixel art. Keep the 40 px canvas
-- and (20,20) pivot for particles already in saved battles. The engine
-- still handles spin, arc, flight scale and landing.
local function projectile(rows)
    local palette={
        x=0x151511, d=0x34372d, m=0x65644c, l=0xaca482,
        s=0x818a7c, b=0x598197, y=0xc2a655
    }
    local pixels=love.image.newImageData(40,40)
    local left=20-math.floor(#rows[1]/2)
    local top=20-math.floor(#rows/2)
    for y,row in ipairs(rows) do
        for x=1,#row do
            local n=palette[row:sub(x,x)]
            if n then
                pixels:setPixel(left+x-1,top+y-1,math.floor(n/65536)/255,math.floor(n/256)%256/255,n%256/255,1)
            end
        end
    end
    local image=love.graphics.newImage(pixels)
    pixels:release()
    return image
end

-- Full-sized icons are separate from the particles.
local function otherGrenade(round)
    local g=love.graphics
    local c=g.newCanvas(40,40)
    g.push("all");g.origin();g.setCanvas(c);g.setShader();g.setScissor();g.setStencilTest()
    g.setBlendMode("alpha");g.clear(0,0,0,0)
    g.setColor(.1,.095,.07);g.rectangle("fill",16,2,8,11,2)
    g.setColor(.56,.5,.32);g.rectangle("fill",18,3,4,9)
    if round then
        g.setColor(.085,.076,.065);g.circle("fill",20,22,15)
        g.setColor(.31,.3,.255);g.circle("fill",20,22,13)
        for j=-2,2 do
            local w=math.sqrt(155-j*j*23)
            g.setColor(.12,.12,.095);g.setLineWidth(1.7)
            g.line(20-w,22+j*4.6,20+w,22+j*4.6)
            g.line(20+j*4.6,22-w,20+j*4.6,22+w)
        end
        g.setColor(.57,.53,.42);g.rectangle("fill",12,14,3,2)
    else
        g.setColor(.07,.06,.04);g.rectangle("fill",10,8,20,29,3)
        g.setColor(.21,.205,.155);g.rectangle("fill",12,10,16,25,1)
        g.setColor(.61,.54,.27);g.rectangle("fill",12,13,16,3)
        g.setColor(.42,.4,.29);g.rectangle("fill",13,17,3,15)
        g.setColor(.07,.06,.04);g.setLineWidth(4);g.line(17,3,28,3,32,12,32,28)
        g.setColor(.57,.59,.49);g.setLineWidth(2);g.line(17,3,28,3,32,12,32,28)
    end
    g.pop()
    local pixels=c:newImageData()
    local image=g.newImage(pixels);pixels:release();c:release()
    return image
end
local function art()
    if gsEi39 then return end
    local g=love.graphics
    local c=g.newCanvas(40,40)
    g.push("all");g.origin();g.setCanvas(c);g.setShader();g.setScissor();g.setStencilTest()
    g.setBlendMode("alpha");g.clear(0,0,0,0)
    g.setColor(.08,.08,.065);g.rectangle("fill",16,3,8,11,2)
    g.ellipse("fill",20,22,11,14)
    g.setColor(.3,.35,.33);g.ellipse("fill",20,22,9,12)
    g.setColor(.14,.16,.13);g.rectangle("fill",9,14,22,16,3)
    for j=0,3 do
        for i=0,4 do
            local v=.23+.071*(3-math.abs(i-1))
            g.setColor(v*.93,v,v*.81);g.rectangle("fill",10+i*4,15+j*3.5,3,3)
        end
    end
    g.setColor(.55,.59,.55);g.rectangle("fill",17,5,6,5)
    g.setColor(.24,.4,.51);g.rectangle("fill",17,4,6,3)
    g.pop()
    local pixels=c:newImageData()
    loot_gsEi39=g.newImage(pixels);pixels:release();c:release()
    loot_gsMk3,loot_gsKugel=otherGrenade(false),otherGrenade(true)
    gsKugel=projectile({
        "...xx...", "..xllx..", ".xxxxxx.", "xlmdmmdx", "xmmdmmdx",
        "xddxdddx", "xmmdmmdx", ".xddmdx.", "..xxxx.."
    })
    gsEi39=projectile({
        "..xx..", "..bb..", ".xssx.", "xlmmdx", "xddddx", "xmmdmx", ".xddx.", "..xx.."
    })
    gsMk3=projectile({
        ".xxxx.", ".xsssx", "xxxxxs", "xyyyxs", "xmddxs", "xmddxs", "xmddxx", "xdddxx", "xdddx.", "xxxxx."
    })
    lootText_gsKugel="Kugelhandgranate / defensive"
    lootText_gsMk3="Mk 3 / offensive"
    lootText_gsEi39="Eihandgranate 39 / defensive sleeve"
end
local ord=QM.Ordnance
if ord then
    QM.Explosions.register{id="gs_mk3_he",based_on="frag",blastRadius=90,blastDamage=65,fragRadius=50,fragDamage=15}
    ord.register{id=mk3ID,name="Mk 3 offensive",kind="thrown",sprite="gsMk3",range=450,explosion="gs_mk3_he"}
    ord.register{id=kugelID,name="Kugelhandgranate",kind="thrown",sprite="gsKugel",range=260,explosion="mineExplosion"}
    ord.register{id=eggID,name="Eihandgranate 39",kind="thrown",sprite="gsEi39",explosion="mineExplosion"}
    ord.register{id=stickID,name="Stielhandgranate",kind="thrown",sprite="fragVc",explosion="mineExplosion"}
    ord.register{id=mkID,name="Mk 2",kind="thrown",sprite="frag",explosion="mineExplosion"}
end
-- One rare grenade per selected Volkssturm recruit. Replace the first
-- standard frag if he already carries one. Never multiply an endless stock.
local function issue(d,kind)
    if kind=="corpse" or not d or d.dead==1 or d.gsKugelChecked or d.qmUnit or not german(d) then return end
    local unit=d.gsRogue or d.gsGroup or d.tag
    if unit~="volks" and unit~="gsVolks" and not (unit=="french" and d.faction=="allied") then return end
    d.gsKugelChecked=true
    if chance(tonumber(options().kugel_rate) or 5) then
        d.gsKugelStock=1
        d.frags=math.max(1,tonumber(d.frags) or 0)
    end
end
F.issue=issue
QM.Events.on("soldier_spawned",issue,"garands_and_sturmzug")
local function drawsEgg(d)
    local o=options()
    if o.eggs==false then return false end
    if d.faction=="axis" or d.gsRogue then return chance(tonumber(o.enemy_eggs) or 50) end
    local mode=tonumber(o.german_frag) or 1
    return mode==1 or mode==2 and chance(50)
end
local function useCaptured(d,k)
    if (tonumber(d[k]) or 0)<=0 then return false end
    d[k]=d[k]-1
    return true
end
local function mark(d,p,loot)
    if not ord or not d or p.qmOrdnance then return end
    if p.sprite~="frag" and p.sprite~="fragVc" then return end
    local id
    if useCaptured(d,loot and "gsKugelLoot" or "gsKugelStock") then id=kugelID
    elseif useCaptured(d,loot and "gsEggLoot" or "gsEggStock") then id=eggID
    elseif loot then id=stickID
    elseif german(d) then id=drawsEgg(d) and eggID or stickID
    elseif tonumber(options().us_frag)==1 then id=mk3ID
    else id=mkID end
    if id==eggID or id==mk3ID or id==kugelID then
        art()
        local g=ord.byId[id]
        p.sprite,p.xoffset,p.yoffset=g.sprite,20,20
        if id~=eggID and p.targetx and p.targety and d.x and d.y then
            local reach=g.range
            local r=dist(d,p.targetx,p.targety)
            if r>reach then
                p.targetx=d.x+(p.targetx-d.x)*reach/r
                p.targety=d.y+(p.targety-d.y)*reach/r
                p.lob=p.x and p.y and dist(p,p.targetx,p.targety) or reach
            end
        end
    elseif options().shrapnel==false then return end
    -- QuarterMaster handles this instead of the normal sprite branch and
    -- calls createExplosion exactly once, using the unmodified frag preset.
    p.qmOrdnance,p.qmBy=id,d
end
local throwing=false
local function thrown(game,loot)
    return function(i,...)
        local list=player and player.particles
        local d=type(i)=="table" and i or player and player.deployedTroops and player.deployedTroops[i]
        if throwing or not list or not d or d.qmUnit then return game(i,...) end
        local n=#list
        throwing=true
        local r=pack(pcall(game,i,...))
        throwing=false
        if not r[1] then error(r[2],0) end
        for j=n+1,#list do safe(mark,d,list[j],loot) end
        return unpack(r,2,r.n)
    end
end
local function convert(d,list,first)
    for i=first,#list do
        local item=list[i]
        if item.name=="loot_frag" then
            if useCaptured(d,"gsKugelStock") or useCaptured(d,"gsKugelLoot") then
                art();item.name="loot_gsKugel"
            elseif useCaptured(d,"gsEggStock") or useCaptured(d,"gsEggLoot") or
                (options().egg_loot~=false and german(d) and drawsEgg(d)) then
                art();item.name="loot_gsEi39"
            end
        end
    end
end
local function dropped(game)
    return function(d,...)
        local list=player and player.lootables
        if not list or type(d)~="table" then return game(d,...) end
        local first=#list+1
        local r=pack(game(d,...))
        if (tonumber(d.frags) or 0)<100 then safe(convert,d,list,first) end
        return unpack(r,1,r.n)
    end
end
local function collected(game)
    return function(d,name,...)
        local key=name=="gsKugel" or name=="loot_gsKugel"
        if type(d)~="table" or not (key or name=="gsEi39" or name=="loot_gsEi39") then return game(d,name,...) end
        -- Follow whichever inventory route the game uses: an extra carried
        -- frag or a separate throwLootFrag item. Never award a second grenade.
        local before=tonumber(d.frags) or 0
        local r=pack(game(d,name:sub(1,5)=="loot_" and "loot_frag" or "frag",...))
        local k=(key and "gsKugel" or "gsEgg")..((tonumber(d.frags) or 0)>before and "Stock" or "Loot")
        d[k]=(tonumber(d[k]) or 0)+1
        return unpack(r,1,r.n)
    end
end
local installed={}
local function install()
    if not installed.blast and type(createExplosion)=="function" then
        createExplosion=explosions(createExplosion);installed.blast=true
    end
    if not installed.frag and type(throwFrag)=="function" then
        throwFrag=thrown(throwFrag,false);installed.frag=true
    end
    if not installed.loot and type(throwLootFrag)=="function" then
        throwLootFrag=thrown(throwLootFrag,true);installed.loot=true
    end
    if not installed.drop and type(dropLoot)=="function" then
        dropLoot=dropped(dropLoot);installed.drop=true
    end
    if not installed.pickup and type(applyLoot)=="function" then
        applyLoot=collected(applyLoot);installed.pickup=true
    end
end
local function ready() install();safe(art) end
QM.Events.on("game_loaded",ready,"garands_and_sturmzug")
QM.Events.on("battle_start",ready,"garands_and_sturmzug")
install()
return F
