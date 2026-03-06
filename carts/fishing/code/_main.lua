
rx,ry=1,1
score=0

function _init()
 poke(0x5f5f,0x10)
 memset(0x5f70,0xff,16)
 shake,t=0,0
 init_game()
 fade()
 menuitem(1,"restart",function()init_game()end)
end

function init_game()
 init_inv()
 objs={to_update={},ingr={},en={},to_draw={}}
 for i=0,4 do objs.to_draw[i]={}end
 _ru3={objs.to_update,objs.to_draw[3]}
 _ru2i={objs.to_update,objs.to_draw[2],objs.ingr}
 load_map_from_file()
 local cx,cy=rx*128+64,ry*128+64
 roomx,roomy=cx,cy
 camx,camy=cx-64,cy-64
 shkx,shky,camrx,camry,anim_info=0,0,0,0,{}
 for d in all(split2d(
 "pl,idle,.05,32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39|pl,run,.05,48,49,50,51|kelp,small,.065,104|kelp,medium,.065,109,110,111|kelp,large,.065,105,106,107,108"))do
  if(not anim_info[d[1]])anim_info[d[1]]={dt=d[3]}
  local f={}for i=4,#d do add(f,d[i])end
  anim_info[d[1]][d[2]]=f
  anim_info[d[1]].dt=d[3]
 end
 inv.open,inv.placing,inv.swap_from,inv.cd=false,false,0,0
 score=0
 pl=create_pl(cx,cy)
 create_fish(cx+14,cy-6,"fish_1")
 for i=0,2 do create_crop(cx-26+i*16,cy-16,"kelp")end
 inv_add"scissors"
 inv_add("kelp_leaf",3)
 inv_add("stone",5)
 inv_add("stick",5)
 inv_add("can",2)
 game_state="playing"
end

local _upd={
 playing=function()
  if(inv)upd_inv()
  t+=1
  if(t%400==0)spawn_o(rx*128+rnd(100)+14,ry*128+rnd(100)+14, -- spawn ~every 6s inside room walls
   rnd(1)<.6 and"stone"or"stick")
 end,
 gameover=function()if(btnp'4'or btnp'5')init_game()end
}
function _update60()
 local uobjs=get_room_objs'to_update'
 for obj in all(uobjs)do obj:update()end
 if(game_state=="playing")update_camera()
 local f=_upd[game_state]
 if(f)f()
end

camx,camy,shkx,shky,camrx,camry=0,0,0,0,0,0

function draw_playing()
 cls(0)
 xmod,ymod=camx+shkx,camy+shky
 camera(xmod,ymod)
 pal(15,0)
 map(0,0,0,0,WORLD_TILES_W,WORLD_TILES_H)
 for y=0,18,2 do
  for x=0,18,1.2 do
   local wx,wy=flr(xmod/16)*16+x*8,flr(ymod/16)*16+y*8
   p=sin((time()-wx*.01-wy*.02)*.2)
   if(p<.8)fillp(ˇ) if(p>.5)rectfill(wx,wy,wx+15,wy+15,13)
  end
 end
 fillp()
 draw_objects()
 -- hunger bars + starving flash (world space)
 local warn=false
 for f in all(objs.en)do
  rectfill(f.x-8,f.y+6,f.x+7,f.y+7,1)
  rectfill(f.x-8,f.y+6,f.x-8+flr(f.hunger*.15),f.y+7,
   f.hunger>50 and 11 or(f.hunger>25 and 9 or 8))
  if f.die_t and f.die_t>0 then
   warn=true
   if(t%20<10)print("!",f.x-2,f.y-10,8)
  end
  -- repro sparkle
  if(f.repro and f.repro>0 and t%40<5)print("*",f.x+3,f.y-10,10)
 end
 if inv.placing then
  draw_place_cursor()po("❎:place 🅾️:cancel")
 else
  draw_held_tool()
 end
 camera()
 -- hud
 po("fish:"..#objs.en.." score:"..score,2,2,7)
 if(warn and t%30<15)po("fish starving!",26,10,8)
 if(inv.open)draw_inv_menu()
 if(inv.placing)po("❎:place 🅾️:cancel")
 if(inv_tool()and not inv.open)po(inv_tool().name,nil,nil,7)
 pal()
end

function draw_gameover()
 cls(0)
 po("all fish died!",26,52,8)
 po("score:"..score,46,62,7)
 po("❎ restart",42,72,7)
end

local _drw={playing=draw_playing,gameover=draw_gameover}
function _draw()
 local f=_drw[game_state]
 if(f)f()
 if _pf>0 then
  if _pf==1 then
   _pi=_pe
  else
   _pi+=(_pe-_pi)/_pf
  end
  _pf-=1
 end
 local pix=6+flr(_pi/20+.5)
 if pix!=6 then
  for x=0,15 do
   pal(x,_shex[sub(_pl[x],pix,pix)],2)
  end
 else
  pal()
 end
end

_shex={}
for i=0,15 do
 _shex[sub("0123456789abcdef",i+1,i+1)]=i
end
_pl=split"00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
for i=1,#_pl do
 _pl[i-1]=_pl[i]
end _pl[16]=nil
_pi,_pe,_pf=0,0,0

function fade(from,to,f)
 _pi,_pe,_pf=from or -100,to or 0,f or 30
end
