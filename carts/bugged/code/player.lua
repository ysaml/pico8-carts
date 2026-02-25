psps,muzzle,butarr,dirx,diry=split"8,171,13,29,26,23,5",split "64,65,66,67,68,69",split "1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1",split "0,-1,1, 0,0, -0.71, 0.71,0.71,-0.71",split "0, 0,0,-1,1, -0.7,-0.7,0.7,0.7"

function ctrlplayer(p)
local acc = p.acc
if p.muztim < #muzzle then
p.muztim += 0.75
end
p.tim = max(0,p.tim - player_rate)
shooting=false
if btn(5) or btn(4) then
shooting = true

if p.tim == 0 then
if (p.bul > #eq_flowers) p.bul = 1

add_bullet(eq_flowers[p.bul], p.x, p.y - 8, p)
p.muztim,p.tim = 1,2
p.bul += 1
end
if btn(4) then
acc *= 0.6
p.tim -= 0.05
end
end
local dir=butarr[1+(btn()&0b1111)]
local xx=dirx[dir]
p.fr={psps[selectedsp]+1+(xx==0 and 0 or abs(xx)/xx)}
if lastdir!=dir and dir>=5 then
px=flr(px)+0.5
py=flr(py)+0.5
end
p.x+=dirx[dir]*acc
p.y+=diry[dir]*acc
lastdir=dir
if p.x > 120 then
p.x = 120
elseif p.x < 0 then
p.x = 0
end
if p.y > 112 then
p.y = 112
elseif p.y < 4 then
p.y = 4
end
end
function add_player(x, y)
local p = makespr(x, y)
p.cry,p.sz,p.name,p.sp,p.bul,p.acc,p.tim,p.score,p.muztim,p.state,p.maxhp,p.cryst,p.hp="",4,"player",psps[selectedsp]+1,1,1.25,2,0,6,"alive",3,0,5
p.fr = { p.sp }
pl = p
function p:update()
if (p.state == "dead") p.y += global_spd * 0.2 return 0
p.inv -= 0.1
ctrlplayer(p)
end
function p:increase_hp()
if (p.state == "dead") return 0
p.hp += 1
sfx(9)
add_floater(p.x+1, p.y, "♥")
if (p.hp > 9) p.hp = 9
end
function p:draw()
local x, y = p.x, p.y
if (t % 10 == 0) add_particle(x , y + 6, 2.5, p.hp > 1 and 7 or -1)

if p.hp > 0 then
spr(muzzle[flr(p.muztim)], x, y - 10)
if (p.inv > 0 ) oval( x-4,y-4, x+11,y+11, rnd(split "7, 9,11"))
end 
anim(p, p.sp, 0, 0, false)
if (honey.active) outline_sprite(116,x+sin(time()/1.5)*8,y+cos(time()/1.5)*8)
end
function p:collide(b)
if (p.inv > 0 or p.state == "dead") return 0
freeze, p.inv = 10,invf
add_shockwave(p.x+4, p.y-4, 10, 11, 1)
p:take_damage(1, b)
b:take_damage(1, p)
end
function p:take_damage(dmg,en)
if dmg > 0 then
if (relics[honey] and en.name != "flower") then
if (honey.active) honey.active = false sfx(7) timer:start(honey.timer, function() honey.active = true end) return
end
p.hp -= dmg
shake,p.shake,p.flash = 5, 30, invf
if relics[fangs] then
for e in all(enemies) do
local x, y = e.x, e.y
e:take_damage(fangs.damage, p)
add_floater(x, y, "x")
add_particle(x , y , 5, 8)
end
end
if p.hp < 1 then
music(-1)
play_sfx(split "8,12")
p.state ,killer = "dead",en.name 
add_particle(p.x , p.y , 8)
if (kills>skin*10) skin+=1 dset(1,skin) unlck=true
if p.score > high[1] then
newhigh,highscore = p.score, p.score
dset(4,killer)
high[1] = p.score
for i=1,4 do
dset(i+7,high[i])
end
end
over=true start_coroutine(slowdown, "slowdown") timer:start(100, function() _drw,_upd = draw_over,update_over timer:reset() shake = 6 end)
end
play_sfx(split "5,11")
end
end
add(players, p)
end