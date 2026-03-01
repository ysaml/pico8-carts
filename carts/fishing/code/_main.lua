objs={to_update={},to_draw={},ingr={},en={}}
for i=0,4 do objs.to_draw[i]={} end

rx,ry,roomx,roomy=0,0,0,0
tr_wrap,tr_wx,tr_wy=false,0,0
tr_tx,tr_ty=0,0
menu_idx=1
has_save,has_world_save=false,false
saved_world_seed=0
saved_rx,saved_ry=0,0
saved_plx,saved_ply=0,0
pending_load=false

menu_opts=split"new game,load game"

function clear_save_data()
 dset(0,0)dset(1,0)dset(2,0)dset(3,0)dset(4,0)
 dset(5,0)dset(7,0)dset(8,0)
 for i=16,34 do dset(i,0) end
 has_save,has_world_save=false,false
 saved_world_seed=0
 saved_rx,saved_ry=0,0
 saved_plx,saved_ply=0,0
end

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
 has_world_save=dget(2)==1
 has_save=dget(0)==1 and has_world_save
 saved_world_seed=flr(dget(1))
 saved_rx,saved_ry=flr(dget(3)),flr(dget(4))
 if dget(5)==1 then
  saved_plx,saved_ply=dget(7),dget(8)
 else
  saved_plx,saved_ply=0,0
 end
 shake,t,menu_idx=0,0,1
 game_state="menu"
 if dget(6)==1 and has_save then
  dset(6,0)
  start_game_transition(true)
 end
 fade()
end

function save_game_meta()
 save_world_state()
 dset(5,1)dset(7,pl.x)dset(8,pl.y)
 save_inv()
 dset(0,1)dset(1,world_seed)dset(2,1)dset(3,rx)dset(4,ry)
 has_save,has_world_save=true,true
 saved_world_seed=world_seed
 saved_rx,saved_ry=rx,ry
 saved_plx,saved_ply=pl.x,pl.y
end

function persist_current_room()
 return
end

_save_ctr=0
function save_if_needed()
 _save_ctr+=1
 if(_save_ctr>=3)_save_ctr=0 save_game_meta()
end

function init_game(is_load)
 init_inv()
 if is_load then load_inv() end
 _tmr_rst()
 -- [opt] reset all obj lists in one pass
 objs.to_update,objs.ingr,objs.en={},{},{}
 for i=0,4 do objs.to_draw[i]={} end
 init_world_gen((is_load and saved_world_seed>0) and saved_world_seed or nil)
 if(is_load and has_world_save)load_world_state()
 rx,ry=flr(WORLD_CHUNKS_X/2),flr(WORLD_CHUNKS_Y/2)
 if is_load then
    rx,ry=mid(0,saved_rx,WORLD_CHUNKS_X-1),mid(0,saved_ry,WORLD_CHUNKS_Y-1)
 end
 roomx,roomy=rx*128+64,ry*128+64
 local plx,ply=roomx,roomy
 if is_load and dget(5)==1 then
  plx=mid(rx*128+4,saved_plx,rx*128+124)
  ply=mid(ry*128+4,saved_ply,ry*128+124)
 end
 camx,camy=roomx-64,roomy-64
 shkx,shky,camrx,camry=0,0,0,0
 inv.open,inv.placing,inv.swap_from,inv.cd=false,false,0,0
 pl=create_pl(plx,ply)
 if(not is_load)save_game_meta()
 game_state="playing"
end

function start_game_transition(is_load)
 pending_load=is_load and true or false
 fade(0,-100,30)
 _tmr_add(30,function()
    init_game(pending_load)
  fade()
 end)
end

-- [opt] shared nav cycle helper: wraps idx in [1,max]
local function _cyc(v,max) return(v-1)%max+1 end
-- [opt] clamp menu away from disabled load option
local function _mck() if(not has_save and menu_idx==2)menu_idx=1 end

function update_menu()
 _mck()
 if btnp'2'then menu_idx=_cyc(menu_idx-1,2) _mck() end
 if btnp'3'then menu_idx=_cyc(menu_idx+1,2) _mck() end
 if btnp'5'then
     if(menu_idx==1)clear_save_data() start_game_transition(false)
    if(menu_idx==2 and has_save)start_game_transition(true)
 end
end

function update_transition()
 local tx,ty=tr_tx,tr_ty
 camx,camy=lerp(tx,camx,.25),lerp(ty,camy,.25)
 if abs(camx-tx)<1 and abs(camy-ty)<1 then
    camx,camy=roomx-64,roomy-64
    tr_wrap,tr_wx,tr_wy=false,0,0
  game_state="playing"
 end
end

local function _try_pl_pos(x,y,minx,maxx,miny,maxy)
 pl.x,pl.y=mid(minx,x,maxx),mid(miny,y,maxy)
 return not cmap(pl)
end

_tr_ddx,_tr_ddy=0,0
function resolve_transition_spawn()
 if(not pl or not cmap(pl))then
    return
 end
 local minx,maxx=rx*128+4,rx*128+124
 local miny,maxy=ry*128+4,ry*128+124
 local bx,by=pl.x,pl.y
 local sx,sy=sgn(_tr_ddx),sgn(_tr_ddy)
 local depth,px,py,side,off=0,0,0,0,0

 while depth<=4 do
  px,py=bx-sx*depth*8,by-sy*depth*8
    if(_try_pl_pos(px,py,minx,maxx,miny,maxy))then
     return
    end
  side=1
  while side<=5 do
    off=side*8
   if sx!=0 then
        if(_try_pl_pos(px,py-off,minx,maxx,miny,maxy))then
         return
        end
        if(_try_pl_pos(px,py+off,minx,maxx,miny,maxy))then
         return
        end
   else
        if(_try_pl_pos(px-off,py,minx,maxx,miny,maxy))then
         return
        end
        if(_try_pl_pos(px+off,py,minx,maxx,miny,maxy))then
         return
        end
   end
       side+=1
      end
      depth+=1
     end

 local bestx,besty,bestd=bx,by,32767
 for y=miny,maxy,8 do
  for x=minx,maxx,8 do
   pl.x,pl.y=x,y
   if(not cmap(pl))then
    local d=abs(x-bx)+abs(y-by)
    if d<bestd then
     bestd,bestx,besty=d,x,y
    end
   end
  end
 end
 pl.x,pl.y=bestx,besty
end

function start_transition(nrx,nry,wx,wy)
 if(game_state=="transition")return
 wx,wy=wx or 0,wy or 0
 local ddx,ddy=wx!=0 and wx or nrx-rx,wy!=0 and wy or nry-ry
 rx,ry=nrx,nry
 roomx,roomy=rx*128+64,ry*128+64
 tr_wrap,tr_wx,tr_wy=(wx!=0 or wy!=0),wx,wy
 tr_tx,tr_ty=roomx-64,roomy-64
 if wx>0 then tr_tx=WORLD_PX_W
 elseif wx<0 then tr_tx=-CHUNK_PX end
 if wy>0 then tr_ty=WORLD_PX_H
 elseif wy<0 then tr_ty=-CHUNK_PX end
 if pl then
  pl.vx,pl.vy=0,0
  if wx>0 then pl.x=rx*128+8
  elseif wx<0 then pl.x=rx*128+120
  elseif ddx>0 then pl.x=max(pl.x,rx*128+12)
  elseif ddx<0 then pl.x=min(pl.x,rx*128+116) end
  if wy>0 then pl.y=ry*128+8
  elseif wy<0 then pl.y=ry*128+120
  elseif ddy>0 then pl.y=max(pl.y,ry*128+12)
  elseif ddy<0 then pl.y=min(pl.y,ry*128+116) end
 end
 game_state="transition"
 _tr_ddx,_tr_ddy=ddx,ddy
 if pl then resolve_transition_spawn() end
 save_if_needed()
end

-- [opt] dispatch table: replaces if/elseif chain, O(1) lookup
local _upd={
 menu=function()update_menu()end,
 transition=function()update_transition()end,
 playing=function()if(inv)upd_inv() t+=1 end,
}
function _update60()
local uobjs=objs.to_update
local rx0,rx1=rx*128,(rx+1)*128
local ry0,ry1=ry*128,(ry+1)*128
for obj in all(uobjs) do
    if obj==pl or obj.always_update then
        obj:update()
    elseif game_state=="playing" and obj.x>=rx0 and obj.x<=rx1 and obj.y>=ry0 and obj.y<=ry1 then
        obj:update()
    end
end
 if(game_state=="playing")update_camera()
 _tmr_upd()
 local f=_upd[game_state]
 if(f)f()
end

camx,camy,shkx,shky,camrx,camry=0,0,0,0,0,0

function draw_playing()
 cls(0)
 xmod,ymod=camx+shkx,camy+shky
 camera(xmod,ymod)
 map(0,0,0,0,WORLD_TILES_W,WORLD_TILES_H)
 if game_state=="transition" and tr_wrap then
  if tr_wx!=0 then
   local dx=tr_wx>0 and WORLD_PX_W or -CHUNK_PX
   map(rx*16,ry*16,dx,ry*CHUNK_PX,16,16)
  end
  if tr_wy!=0 then
   local dy=tr_wy>0 and WORLD_PX_H or -CHUNK_PX
   map(rx*16,ry*16,rx*CHUNK_PX,dy,16,16)
  end
 end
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
 po(game_state, rx,ry)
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

-- [opt] dispatch table for draw: no repeated game_state string compares
local _drw={
 menu=draw_menu,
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
 local pix=6+flr(_p`i/20+.5)
 if pix!=6 then
  for x=0,15 do pal(x,_shex[sub(_pl[x],pix,pix)],2) end
 else pal() end
 pal(9,12,2)
end

_shex={}
for i=0,15 do _shex[sub("0123456789abcdef",i+1,i+1)]=i end
_pl=split"00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
for i=1,#_pl do _pl[i-1]=_pl[i] end _pl[16]=nil
_pi,_pe,_pf=0,0,0

function fade(from,to,f)
 _pi,_pe,_pf=from or -100,to or 0,f or 30
end