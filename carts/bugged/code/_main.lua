
function _update60()

doshake()
update_coroutines()
timer:update()
t += 1
if _pf > 0 then
if _pf == 1 then
_pi = _pe
else
_pi += (_pe - _pi) / _pf
end
_pf -= 1
end

if freeze > 0.1 then
freeze -= 1
return
end
_upd()
end
function _draw()
cls(ground_col)
if ground_col==12 then 
for y=1, 14 do
for x=2, 13 do
p=sin((time()-x*0.1-y*0.2)*0.2)
if (p < 1) fillp(░)
if (p< 0.8) fillp(ˇ)
if (p> 0.5) rectfill(x*8,y*8,(x+1)*8-1,(y+1)*8-1,13)
end
end
fillp()
end
draw_leaves()
_drw()
-- rectfill(0, -8, 128, 0, 0)
local pix = 6 + flr(_pi / 20 + 0.5)
if pix != 6 then
for x = 0, 15 do
pal(x, _shex[sub(_pl[x], pix, pix)], 2)
end
else
pal()
end
end
function _init()
cartdata("flwr")
high,coroutines={},{}
if dget(0)==1 then
skin,selectedsp=dget(1),dget(2)--,dget(6),dget(7),dget(12)
for i=1,4 do
high[i]=dget(i+7)
end
else
skin,selectedsp,high=2,1,split("0,0,0,0")
dset(0,1)
end
intro()
poke(0x5f5f, 0x10)
memset(0x5f70, 0xff, 16)
resetgame()
end

function resetgame()
music()
bullet = class:new({
self = {},
name = "player",
p = {},
x = 0,
y = 0,
w = 8,
h = 8,
hp = 1,
spd_x = nil,
spd_y = 0,
damage = 1,
cost = 1,
offs=0,
isbullet = true,
sz = 8,
shadow = function(_𝘦𝘯𝘷)
ovalfill(x,y,x + 7,y + 14,0)
end,
draw = function(_𝘦𝘯𝘷)
spr(sp, x, y)
end,
update = function(_𝘦𝘯𝘷)
if y < 4 and relics[pogo] then 
spd_y *= -1
waizy.ens={}
end
if y < -8 or x > 128 or x < -8 or y > 128 then
kill(_𝘦𝘯𝘷)
else
y += spd_y
x += spd_x and spd_x or sin(y/64+offs) * global.bullet_spread * (btn(4) and 0.25 or 1)
end
end,
collide = function(_𝘦𝘯𝘷, en)
take_damage(_𝘦𝘯𝘷, en)
end,
take_damage = function(_𝘦𝘯𝘷, en)
if damage==0 then return end
add_particle(x, y, 3, 7)
en:take_damage(damage, p)
kill(_𝘦𝘯𝘷)
end,
kill = function(_𝘦𝘯𝘷)
damage = 0
del(bullets, self)
end,
passive = function(_𝘦𝘯𝘷)
end,  
init = function(_𝘦𝘯𝘷, tbl)
spd_y = global.bullet_spd
end
})

flowy = bullet:new({
sp = 16,
cost = 1,
desc = "flowy\n++flowy dmg",
passive = function(_𝘦𝘯𝘷)
flowy.damage += 0.5
end
})

cake=bullet:new({
sp = 17,
cost = 2,
desc = "cake\nside-shots",
init = function(_𝘦𝘯𝘷, tbl)
for i = -4, 4, 8 do
local b = global.bullet:new({
p = tbl.p,
sp = 17,
x = tbl.x - i,
y = tbl.y + 6,
spd_y = 0,
spd_x = i,
damage=3
})
b.self = b
add(global.bullets, b)
end
bullet:init(_𝘦𝘯𝘷, tbl)
end
})
waizy=bullet:new({
sp = 18,
desc = "waizy\npierces\nenemies",
ens = {},
take_damage = function(_𝘦𝘯𝘷, en)
local hit = false
for e in all(ens) do
if e == en then
hit = true
break
end
end
if hit then return end
en:take_damage(damage, p)
add(ens, en)
end,
init = function(_𝘦𝘯𝘷, tbl)
ens = {}
bullet:init(_𝘦𝘯𝘷, tbl)
end
})

gumble = bullet:new({
sp = 19,
desc = "gumble\nsplits",
kill = function(_𝘦𝘯𝘷)
for i = -1, 1, 2 do
local b = global.bullet:new({
p = p,
sp = 19,
x = x + (i*12),
y = y ,
spd_y = -rnd(3),
spd_x = -i *spd_y
})
b.self = b
add(bullets, b)
end
del(bullets, self)
end
})

corpsebloom = bullet:new({
sp = 20,
cost = 3,
desc = "corpsebloom\nchance to\ndrop crystls",
collide = function(_𝘦𝘯𝘷, en)
add_random_pickup(x + 4, y, "mult", 3) 
take_damage(_𝘦𝘯𝘷, en)
end
})

cone = bullet:new({
sp = 21,
cost = 3,
desc = "cone\ntripple-shots",
init = function(_𝘦𝘯𝘷, tbl)
for i = -10, 10, 20 do
local b = global.bullet:new({
p = tbl.p,
sp = 21,
x = tbl.x - i,
y = tbl.y + 6
})
b.self = b
add(global.bullets, b)
end
bullet:init(_𝘦𝘯𝘷, tbl)
end
})

revolc=bullet:new({
sp=2,
cost = 2,
crit_chance =1,
desc = "revolc\n++luck\n++crit chance",
passive = function(_𝘦𝘯𝘷)
global.max_chance *= 1.1
crit_chance *=1.1
end,
take_damage = function(_𝘦𝘯𝘷, en)
local dmg = 1
if rnd(crit_chance)>1 then 
dmg *= flr(rndrange(2,5))
add_floater(x, y,"crit!")
end
en:take_damage(dmg, p)
kill(_𝘦𝘯𝘷)
end
})
popy=bullet:new({
sp = 11,
cost = 3,
count = 0,
desc = "popy\nshoot\nrandom flwr\nup to 3x!",
init = function(_𝘦𝘯𝘷, tbl)
if tbl.count < 2 then
local f = rnd(global.eq_flowers)
f.count = count+1
global.add_bullet(f, tbl.x+rnd({-10,10}), tbl.y+5, tbl.p)
bullet:init(_𝘦𝘯𝘷, tbl)
else
count = 0
end
end
})
rose=bullet:new({
sp = 73,
cost = 2,
desc = "rose\n10% 99 dmg\n10% take 1 dmg",
take_damage = function(_𝘦𝘯𝘷, en)
local dmg=1
if (rnd(100)<10) dmg=99 add_floater(x, y,"99!") if(p.hp > 1) p:take_damage(1,p)
en:take_damage(dmg,p)
kill(_𝘦𝘯𝘷)
end
})
purity = bullet:new({
sp = 1,
desc = "purity\nremove all\nflwrs\n++chance of\ncursed flwrs",
chance = 1,
passive = function(_𝘦𝘯𝘷)
global.eq_flowers = {}
chance *= 0.75
end
})

dia = bullet:new({
sp = 72,
desc = "emerald\ngem val. x2\ncan't lure gems\nwhile in hand"
})
broken=bullet:new({
sp= 12,
cost=0,
desc="dreid\nneeds water...",
damage=0
})

relic=bullet:new({
isrelic=true,
isbullet=false,
cost=0
})
skip=relic:new({
sp= 57,
isrelic=false,
desc="...skip",
})
deesknees=relic:new({
sp=56,
desc="deesknees\nincrease firerate",
passive=function(_𝘦𝘯𝘷)
global.player_rate*=1.15
end
})
honey=relic:new({
sp=40,
desc="honey\npassive shield",
timer=500,
active=false,
passive=function(_𝘦𝘯𝘷)
timer*=0.9
active=true
end
})
eyes=relic:new({
sp=206,
desc="eyes\ndestroys bullets\nperiodically",
passive=function(_𝘦𝘯𝘷)
start_coroutine(eye_shoot,"eye_shoot")
global.eye_delay*=0.8
end
})
fangs=relic:new({
damage = 1,
sp = 222,
desc = "fangs\nbite them back",
passive = function(_𝘦𝘯𝘷)
damage += 0.75
end
})
wings=relic:new({
sp = 254,
desc = "wings\n++drop chance\n++enemy speed",
passive = function(_𝘦𝘯𝘷)
global.enemy_spd *=1.2
global.max_chance += 0.5
end
})

antennae=relic:new({
sp = 238,
desc = "antennae\n++enemies\n++inv frames",
passive = function(_𝘦𝘯𝘷)
global.enemy_max += 5
global.invf *= 1.5
end
})

water=relic:new({
sp = 112,
cost = 3,
desc = "watering can\nwater your\nflwrs",
times = 0,
passive = function(_𝘦𝘯𝘷)
times+=1
broken.damage+=1
broken.sp=70
broken.isbullet=true
broken.desc ="dreid\nwatered.."..times.."x\nfree"
end
})

shovel=relic:new({
sp = 113,
cost = 2,
chance = 100,
desc = "shovel\nfind more gems",
passive = function(_𝘦𝘯𝘷)
chance = 8
global.max_chance *= 0.9
end
})

pogo=relic:new({
sp = 114,
cost = 3,
desc = "spring\nbouncy flwrs"
})
pot=relic:new({
sp=115,
cost=2,
damage=10,
desc = "pot\nplant more flwrs",
passive = function(_𝘦𝘯𝘷)
global.fl_size = min(global.fl_size+1,4)
if global.fl_size==4 then 
isbullet=true 
end
end
})
blw=relic:new({
sp = 4,
desc = "leaf blower\n++flwr speed\n++flwr spread",
passive = function(_𝘦𝘯𝘷)
global.bullet_spd *= 1.15
global.bullet_spread += 1.2
end
})
fade(-100,-0, 30)
items,curs,flowers,upgrades,relics,bullets,plants,en_bullets,enemies,pickups,blockers,particles_l,shockwaves_s,floaters,players,pl={water,shovel,pogo,pot,blw},{rose,gumble,corpsebloom,dia,broken,popy},{revolc,waizy,cone,purity,flowy,cake},{{honey,deesknees},{eyes,fangs},{antennae,wings},{broken,broken}},{},{},{},{},{},{},{},{},{},{},{}
ground_col,emode,titley,t,wave,loop=unpack_split'12,"test",60,0,0,0'
timer:reset()
lastdir,selx,fl_size,eye_delay,selectedoption,global_spd,shake,freeze,bullet_spread,bullet_spd,player_rate,invf,multiplier,normal_fade,max_chance,conf,enemybra_index,enemyspr_index,enemyboss_index,enemy_max,kills,enemy_hp,enemy_delay,enemy_spd,region,currentboss,killer,spawn_num=unpack_split'0,0,2,40,1,1,0,0,2,-2.5,0.2,2,1,0,0.15,50,0,0,1,10,0,2,50,1,1'
en_spr=split2d"34,35,36|50,51,52|37,38,39|53,54,55|192,193,194|208,209,210|195,196,197|211,212,213|224,225,226|227,228,229|240,241,242|243,244,245|187|188|189|157"
over,ruffa,flower_room,showoptions,unlck,snowing=false,false,false,false,false,false
_drw,_upd,eq_flowers,offered_flower,coroutines,ripples=draw_start,update_start,{flowy},{},{},{}
create_leaves()
add_leaf_platform(0)
if reachbos then 
add_pickup(60,30, "flower", rnd(flowers),-1)
else 
add_pickup(60,30, "flower", flowy,-1)
end
confuse()

end
function slowdown()
yield(210)
while global_spd != 0 do
global_spd -= 0.22
if global_spd < 0 then
global_spd = 0
end
yield(30)
end
end
function confuse()
timer:start(
conf,
confuse
)
local e = rnd(enemies)
if (e and not e.isboss) e.wait += 10
end
function speedup()
while global_spd < 1 do
global_spd += 0.15
yield(20)
end
global_spd = 1
end

_shex = {
["0"] = 0, ["1"] = 1,
["2"] = 2, ["3"] = 3, ["4"] = 4, ["5"] = 5,
["6"] = 6, ["7"] = 7, ["8"] = 8, ["9"] = 9,
["a"] = 10, ["b"] = 11, ["c"] = 12,
["d"] = 13, ["e"] = 14, ["f"] = 15
}
_pl = {
[0] = "00000015d67",
[1] = "0000015d677",
[2] = "00249a77777",
[3] = "0000249a777",
[4] = "0000249a777",
[5] = "000015d6777",
[6] = "0015d677777",
[7] = "015d6777777",
[8] = "000028ef777",
[9] = "000249a7777",
[10] = "00249a77777",
[11] = "00013b77777",
[12] = "00013c77777",
[13] = "00015d67777",
[14] = "00024ef7777",
[15] = "0024ef77777"
}
_pi,_pe,_pf = 0,0,0

function fade(from, to, f)
_pi,_pe,_pf  = from,to,f
end
function intro()
for i=0,100 do
cls(0)
spr(169, 10, 80,2,2)
po("spilledspaghet\n@mielsmiels",10,98,0,9)
flip()
if (btn() != 0) break
end
end