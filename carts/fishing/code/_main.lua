objs={to_update={},to_draw={},ingr={},en={}}
for i=0,4 do objs.to_draw[i]={} end

rx,ry,roomx,roomy=0,0,0,0
world_size,world_min_idx,world_max_idx=3,0,2
menu_idx,size_idx=1,1
has_save,has_world_save=false,false
saved_world_size,saved_world_seed=3,0
pending_world_size,pending_load=3,false

menu_opts=split"new game,load game"
size_opts=split"small,medium,large"

function _init()

 for i=0,100 do
  cls(0) spr(169,10,80,2,2)
  po("spilledspaghet\n@mielsmiels",10,98,0,9)
  flip()
  if(btn()!=0)break
 end
 poke(0x5f5f,0x10)
 memset(0x5f70,0xff,16)
 cartdata"fishing_save"
 has_world_save=dget(4)==1
 has_save=dget(0)==1 and has_world_save
 saved_world_size=flr(dget(1))
 saved_world_seed=flr(dget(3))
 if(saved_world_size<1 or saved_world_size>3)saved_world_size=3
 shake,t,menu_idx,size_idx=0,0,1,1
 game_state="menu"
 if dget(6)==1 and has_save then
  dset(6,0)
  start_game_transition(saved_world_size,true)
 end
 fade()
end

function save_game_meta()
 local used=save_world_state()or 0
 dset(0,1)dset(1,pending_world_size)dset(3,world_seed)
 dset(4,used>0 and 1 or 0)dset(5,used)
 has_save,has_world_save=true,used>0
 saved_world_size,saved_world_seed=pending_world_size,world_seed
end

function persist_current_room()
 if(rx and ry)snapshot_room_state(rx,ry)
end

_save_ctr=0
function save_if_needed()
 _save_ctr+=1
 if(_save_ctr>=5)_save_ctr=0 save_game_meta()
end

function init_game(ws,is_load)
 pending_world_size=ws or 3
 _tmr_rst()
 -- [opt] reset all obj lists in one pass
 objs.to_update,objs.ingr,objs.en={},{},{}
 for i=0,4 do objs.to_draw[i]={} end
 init_world_gen(pending_world_size,(is_load and saved_world_seed>0)and saved_world_seed or nil)
 if(is_load and has_world_save)load_world_state()
 world_size=max(world_w,1)
 world_min_idx,world_max_idx=0,world_size-1
 rx,ry=flr(world_size/2),flr(world_size/2)
 roomx,roomy=rx*128+64,ry*128+64
 camx,camy=roomx-64,roomy-64
 shkx,shky,camrx,camry=0,0,0,0
 pl=create_pl(roomx,roomy)
 init_inv()
 if(is_load)load_inv()
 load_room_state(rx,ry)
 if(not is_load)save_game_meta()
 game_state="playing"
end

function start_game_transition(ws,is_load)
 pending_world_size=ws or 3
 pending_load=is_load and true or false
 game_state="menu_fadeout"
 fade(0,-100,30)
 _tmr_add(30,function()
  init_game(pending_world_size,pending_load)
  fade()
 end)
end

-- [opt] shared nav cycle helper: wraps idx in [1,max]
local function _cyc(v,max) return(v-1)%max+1 end
-- [opt] clamp menu away from disabled load option
local function _mck() if(not has_save and menu_idx==2)menu_idx=1 end

function update_menu()
 _mck()
 if btnp(2)then menu_idx=_cyc(menu_idx-1,2) _mck() end
 if btnp(3)then menu_idx=_cyc(menu_idx+1,2) _mck() end
 if btnp(5)then
  if(menu_idx==1)game_state="menu_size"
  if(menu_idx==2 and has_save)start_game_transition(saved_world_size,true)
 end
end

function update_menu_size()
 if(btnp(2))size_idx=_cyc(size_idx-1,3)
 if(btnp(3))size_idx=_cyc(size_idx+1,3)
 if(btnp(4))game_state="menu"
 if btnp(5)then
  dset(10,size_idx)dset(11,flr(rnd'32767'))
  load"fishing_generator"
 end
end

function update_transition()
 local tx,ty=roomx-64,roomy-64
 camx,camy=lerp(tx,camx,.1),lerp(ty,camy,.1)
 if abs(camx-tx)<1 and abs(camy-ty)<1 then
  camx,camy=tx,ty
  game_state="playing"
 end
end

function start_transition(nrx,nry)
 if(game_state=="transition")return
 rx,ry=nrx,nry
 roomx,roomy=rx*128+64,ry*128+64
 if(pl)pl.vx,pl.vy=0,0
 game_state="transition"
 _clear_room_entities()
 load_room_state(rx,ry)
 save_if_needed()
end

-- [opt] dispatch table: replaces if/elseif chain, O(1) lookup
local _upd={
 menu=function()update_menu()end,
 menu_size=function()update_menu_size()end,
 transition=function()update_transition()end,
 playing=function()if(inv)upd_inv() t+=1 end,
}
function _update60()
 update_objects()
 update_camera()
 _tmr_upd()
 local f=_upd[game_state]
 if(f)f()
end

camx,camy,shkx,shky,camrx,camry=0,0,0,0,0,0

function draw_playing()
 cls(0)
 xmod,ymod=camx+shkx,camy+shky
 camera(xmod,ymod)
 map(0,0,0,0,48,48)
 local cx,cy=flr(xmod/16)*16,flr(ymod/16)*16
 for y=0,18,2 do
  for x=0,18 do
   local wx,wy=cx+x*8,cy+y*8
   p=sin((time()-wx*.01-wy*.02)*.2)
   if(p<.8)fillp(ˇ) if(p>.5)rectfill(wx,wy,wx+15,wy+15,6)
  end
 end
 fillp()
 draw_objects()
 draw_gui()
 camera()
 if(inv.open)draw_inv_hud()
end

-- [opt] shared title draw, used by both menu draw fns
local function draw_title()
 cls(0)
 po("kelper",30,52)
end

function draw_menu()
 draw_title()
 for i=1,2 do
  local y=74+(i-1)*10
  local dis=i==2 and not has_save
  local col=dis and 5 or 7
  if i==menu_idx and not dis then print(">",25,y,col) col=10 end
  print(menu_opts[i],32,y,col)
 end
 print("❎ select",8,116,6)
end

function draw_menu_size()
 draw_title()
 print("new game",44,66,7)
 for i=1,3 do
  local y=78+(i-1)*9
  local col=7
  if(i==size_idx)print(">",25,y,col) col=i==size_idx and 10 or 7
  print(size_opts[i],32,y,col)
 end
 print("🅾️ back  ❎ start",8,116,6)
end

-- [opt] dispatch table for draw: no repeated game_state string compares
local _drw={
 menu=draw_menu, menu_fadeout=draw_menu,
 menu_size=draw_menu_size,
 playing=draw_playing, transition=draw_playing,
}
function _draw()
 local f=_drw[game_state]
 if(f)f()
 if _pf>0 then
  if _pf==1 then _pi=_pe
  else _pi+=(_pe-_pi)/_pf end
  _pf-=1
 end
 local pix=6+flr(_pi/20+.5)
 if pix!=6 then
  for x=0,15 do pal(x,_shex[sub(_pl[x],pix,pix)],2) end
 else pal() end
end

_shex={}
for i=0,15 do _shex[sub("0123456789abcdef",i+1,i+1)]=i end
_pl=split"00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
for i=1,#_pl do _pl[i-1]=_pl[i] end _pl[16]=nil
_pi,_pe,_pf=0,0,0

function fade(from,to,f)
 _pi,_pe,_pf=from or -100,to or 0,f or 30
end