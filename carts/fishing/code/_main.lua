objs={to_update={},to_draw={},ingr={},en={}}
for i=0,4 do objs.to_draw[i]={} end

rx,ry,roomx,roomy=0,0,0,0
world_size=3
world_min_idx=0
world_max_idx=2
menu_idx=1
size_idx=1
has_save=false
has_world_save=false
saved_world_size=3
saved_world_seed=0
pending_world_size=3
pending_load=false

menu_opts={"new game","load game"}
size_opts={"small","medium","large"}

function _init()

   for i=0,100 do
      cls(0)
      spr(169,10,80,2,2)
      po("spilledspaghet\n@mielsmiels",10,98,0,9)
      flip()
      if(btn()!=0)break
   end
   poke(0x5f5f,0x10)
   memset(0x5f70,0xff,16)
   cartdata("fishing_save")
   has_world_save=dget(4)==1
   has_save=dget(0)==1 and has_world_save
   saved_world_size=flr(dget(1))
   saved_world_seed=flr(dget(3))
   if(saved_world_size<1 or saved_world_size>3)saved_world_size=3
   shake,t=0,0
   menu_idx=1
   size_idx=1
   game_state="menu"
   if dget(6)==1 and has_save then
      dset(6,0)
      start_game_transition(saved_world_size,true)
   end
   fade()
end

function save_game_meta()
   local used=save_world_state() or 0
   dset(0,1)
   dset(1,pending_world_size)
   dset(3,world_seed)
   dset(4,used>0 and 1 or 0)
   dset(5,used)
   has_save=true
   has_world_save=used>0
   saved_world_size=pending_world_size
   saved_world_seed=world_seed
end

function persist_current_room()
   if(rx and ry)snapshot_room_state(rx,ry)
end

_save_ctr=0
function save_if_needed()
   _save_ctr+=1
   if _save_ctr>=5 then
      _save_ctr=0
      save_game_meta()
   end
end

function init_game(ws,is_load)
   pending_world_size=ws or 3
   _tmr_rst()
   objs.to_update={}
   for i=0,4 do objs.to_draw[i]={} end
   objs.ingr={}
   objs.en={}

   init_world_gen(pending_world_size,(is_load and saved_world_seed>0) and saved_world_seed or nil)
   if is_load and has_world_save then load_world_state() end
   world_size=max(world_w,1)
   world_min_idx=0
   world_max_idx=world_size-1

   rx=flr(world_size/2)
   ry=flr(world_size/2)
   roomx=rx*128+64
   roomy=ry*128+64

   camx=roomx-64
   camy=roomy-68
   shkx,shky,camrx,camry=0,0,0,0

   pl=create_pl(roomx,roomy)
   init_inv()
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

function update_menu()
   if(not has_save and menu_idx==2)menu_idx=1
   if btnp(2) then
      menu_idx-=1
      if(menu_idx<1)menu_idx=2
      if(not has_save and menu_idx==2)menu_idx=1
   end
   if btnp(3) then
      menu_idx+=1
      if(menu_idx>2)menu_idx=1
      if(not has_save and menu_idx==2)menu_idx=1
   end
   if btnp(5) then
      if(menu_idx==1)game_state="menu_size"
      if(menu_idx==2 and has_save)start_game_transition(saved_world_size,true)
   end
end

function update_menu_size()
   if btnp(2) then
      size_idx-=1
      if(size_idx<1)size_idx=3
   end
   if btnp(3) then
      size_idx+=1
      if(size_idx>3)size_idx=1
   end
   if(btnp(4))game_state="menu"
   if btnp(5) then
      dset(10,size_idx)
      dset(11,flr(rnd(32767)))
      load("fishing_generator")
   end
end

function update_transition()
   local tx=roomx-64
   local ty=roomy-68
   camx=lerp(tx,camx,0.1)
   camy=lerp(ty,camy,0.1)
   if abs(camx-tx)<1 and abs(camy-ty)<1 then
      camx=tx
      camy=ty
      _clear_room_entities()
      load_room_state(rx,ry)
      save_if_needed()
      game_state="playing"
   end
end

function start_transition(nrx,nry)
   if(game_state=="transition")return
   persist_current_room()
   rx=nrx
   ry=nry
   roomx=rx*128+64
   roomy=ry*128+64
   if(pl)pl.vx,pl.vy=0,0
   game_state="transition"
end

function _update60()
   update_objects()
   update_camera()
   _tmr_upd()
   if     game_state=="menu"       then update_menu()
   elseif game_state=="menu_size"  then update_menu_size()
   elseif game_state=="playing"    then if(inv)upd_inv() t+=1
   elseif game_state=="transition" then update_transition()
   elseif game_state=="game_over"  then if(btnp(5))_init()
   end
end

camx,camy,shkx,shky,camrx,camry=0,0,0,0,0,0

function draw_playing()
   cls(0)
   xmod=camx+shkx
   ymod=camy+shky
   camera(xmod,ymod)
   map(0,0,0,0,48,48)
   local cx,cy=flr(xmod/16)*16,flr(ymod/16)*16
   for y=0,18,2 do
      for x=0,18 do
         local wx,wy=cx+x*8,cy+y*8
         p=sin((time()-wx*0.01-wy*0.02)*0.2)
         if (p<0.8) fillp(ˇ) if (p>0.5) rectfill(wx,wy,wx+15,wy+15,6)
      end
   end
   fillp()
   draw_objects()
   draw_gui()
   camera()
   if(inv)draw_inv_hud()
end

function draw_title()
   cls(0)
   camera()
   spr(169,46,20,2,2)
   po("spilledspaghet",30,52,7)
end

function draw_menu()
   draw_title()
   for i=1,2 do
      local y=74+(i-1)*10
      local disabled=(i==2 and not has_save)
      local col=disabled and 5 or 7
      if i==menu_idx and not disabled then
         rect(24,y-1,103,y+7,7)
         rectfill(25,y,102,y+6,1)
         col=10
      end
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
      if i==size_idx then
         rect(34,y-1,93,y+7,7)
         rectfill(35,y,92,y+6,1)
         col=10
      end
      print(size_opts[i],42,y,col)
   end
   print("🅾️ back  ❎ start",12,116,6)
end

function _draw()
   if     game_state=="menu" or game_state=="menu_fadeout" then draw_menu()
   elseif game_state=="menu_size"  then draw_menu_size()
   elseif game_state=="playing" or game_state=="transition" then draw_playing()
   elseif game_state=="game_over"  then cls(0) camera() po("game over",64,48)
   end
   if _pf>0 then
      if _pf==1 then _pi=_pe
      else _pi+=(_pe-_pi)/_pf end
      _pf-=1
   end
   local pix=6+flr(_pi/20+0.5)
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
