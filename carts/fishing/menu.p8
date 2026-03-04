pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- menu cart for kelper
-- communicates with fishing.p8 via cartdata
-- handles world generation and saves map to mapdata.p8

function po(t,x,y,c,bg)
 ?"\#"..(c or 0)..(t),x or 2,y or 121,bg or 7
end

-- timer system
_tmrs={}

function _tmr_upd()
 for i=#_tmrs,1,-1 do
  _tmrs[i].t-=1
  if _tmrs[i].t<=0 then
   _tmrs[i].f() deli(_tmrs,i)
  end
 end
end
function _tmr_add(t,f) add(_tmrs,{t=t,f=f}) end

-- fade palette system
_shex={}
for i=0,15 do
 _shex[sub("0123456789abcdef",i+1,i+1)]=i
end
_pl=split"00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
for i=1,#_pl do _pl[i-1]=_pl[i] end
_pl[16]=nil
_pi,_pe,_pf=0,0,0

function fade(from,to,f)
 _pi,_pe,_pf=from or -100,to or 0,f or 30
end

----------------------------
-- world generation
----------------------------
CHUNK_PX=128
WORLD_CHUNKS_X=3
WORLD_CHUNKS_Y=3
WORLD_TILES_W=WORLD_CHUNKS_X*16
WORLD_TILES_H=WORLD_CHUNKS_Y*16
world_seed=0
tg_pad=4
tg_w,tg_h=WORLD_TILES_W+tg_pad*2,WORLD_TILES_H+tg_pad*2
tg={}
tg_tiles=split'1,2,3,4,5,6,16,17,18,19,20,21,22,22,22'

function _tg_idx(v)
 return mid(0,v,15)
end

function _tg_make(seed)
 srand(seed)
 for y=0,tg_h-1 do
  tg[y]={}
  for x=0,tg_w-1 do
   local v=0
   if rnd(1)<0.55 then v=15
   else v=flr(rnd(1)^3*16)
   end
   tg[y][x]=v
  end
 end
 for i=1,5 do
  for y=1,tg_h-3 do
   for x=1,tg_w-3 do
    tg[y][x]=flr((tg[y-1][x-1]+tg[y-1][x]+tg[y-1][x+1]+tg[y][x-1]+tg[y][x+1]+tg[y+1][x-1]+tg[y+1][x]+tg[y+1][x+1])/8)
   end
  end
 end
end

function _tg_write_world()
 for y=0,WORLD_TILES_H-1 do
  for x=0,WORLD_TILES_W-1 do
   local v=tg_tiles[_tg_idx(tg[y+tg_pad][x+tg_pad])+1] + rnd'2'
   v=(v>22 and rnd()<0.5 and 56) or v
   mset(x,y,v)
  end
 end
end

function gen_world(seed)
 world_seed=seed or flr(rnd(32767))
 _tg_make(world_seed)
 _roll_rooms()
 _tg_write_world()
end

-- pack 48x48 map tiles into sfx area and cstore to file
function save_map_to_file()
 for y=0,WORLD_TILES_H-1 do
  for x=0,WORLD_TILES_W-1 do
   poke(0x3200+y*WORLD_TILES_W+x, mget(x,y))
  end
 end
 cstore(0x3200, 0x3200, WORLD_TILES_W*WORLD_TILES_H, "mapdata.p8")
end

-- write empty object list to objdata.p8
function clear_obj_file()
 poke2(0x3200, 0)
 cstore(0x3200, 0x3200, 2, "objdata.p8")
end

----------------------------
-- worldgen: scatter & rooms
-- (config via worldgen_editor.html)
----------------------------
_cat_n=split"gloves,scissors,hammer,net,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,grinder,kiln,pebble"
_sc_n=split"stone,stick,shell,coral,kelp,kelp_leaf,can,paper,plastic,coral_polyp"
_sc_w=split"40,15,10,5,4,3,2,2,2,1"
_sc_mode=2 _sc_dens=2 _sc_clumps=7 _sc_clump_r=3
_rooms={
 {w=8,h=6,tiles=split"255,255,255,255,255,255,255,255,255,255,19,19,19,255,255,255,255,19,58,58,58,19,255,255,255,255,19,58,58,58,19,255,255,255,255,19,19,19,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},
 {w=8,h=6,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,19,19,255,255,255,19,19,19,58,58,19,255,255,19,58,19,19,58,58,19,255,255,19,255,255,19,19,255,255,255,255,255,255,255,255,255",items={},scatter=10},
 {w=5,h=3,tiles=split"255,19,19,19,255,19,56,56,56,19,255,19,19,19,255",items={},scatter=10},
 {w=8,h=6,tiles=split"255,19,19,255,255,255,255,255,19,56,56,19,255,255,255,255,19,56,56,19,255,19,19,255,255,19,19,255,19,56,56,19,255,255,255,255,19,56,56,19,255,255,255,255,255,19,19,255",items={},scatter=10}
}
_rmpl_base={
 {1,17,4},
 {1,37,22},
 {2,6,11},
 {2,6,38},
 {2,36,6},
 {1,8,3},
 {2,19,15},
 {4,27,37},
 {4,9,27},
 {4,38,35}
}


function _roll_rooms()
 srand(world_seed+99)
 -- reset working list from base config
 _rmpl={} for p in all(_rmpl_base) do add(_rmpl,p) end
 _rmpl_on={}
 for i=1,#_rmpl do
  add(_rmpl_on, rnd(100)<(_rmpl[i][4] or 100))
 end
 -- scatter: rooms with scatter>0 get one random placement
 for ri=1,#_rooms do
  local rm=_rooms[ri]
  if rm.scatter and rm.scatter>0 and rnd(100)<rm.scatter then
   for att=1,50 do
    local tx=1+flr(rnd(WORLD_TILES_W-rm.w-2))
    local ty=1+flr(rnd(WORLD_TILES_H-rm.h-2))
    local ok=true
    for j=1,#_rmpl do
     if _rmpl_on[j] then
      local p=_rmpl[j] local pr=_rooms[p[1]]
      if pr then
       if tx<p[2]+pr.w+2 and tx+rm.w>p[2]-2 and
          ty<p[3]+pr.h+2 and ty+rm.h>p[3]-2 then
        ok=false break
       end
      end
     end
    end
    if ok then
     add(_rmpl,{ri,tx,ty,100})
     add(_rmpl_on,true)
     break
    end
   end
  end
 end
end

function _cidx(nm)
 for i=1,#_cat_n do if(_cat_n[i]==nm)return i end return 0
end

function _spick()
 local tot=0 for w in all(_sc_w) do tot+=w end
 local r=rnd(tot) for i=1,#_sc_n do r-=_sc_w[i] if(r<=0)return _sc_n[i] end
 return _sc_n[#_sc_n]
end

function scatter_pickups()
 if(#_sc_n==0)return
 srand(world_seed+1)
 local a,p,c=0x3200,0x3202,0
 local occ={}
 for i=1,#_rmpl do if _rmpl_on[i] then local pl=_rmpl[i] local rm=_rooms[pl[1]]
  if rm then
   for ry=0,rm.h-1 do for rx=0,rm.w-1 do
    local t=rm.tiles[ry*rm.w+rx+1]
    if t and t!=255 then
     local tx,ty=pl[2]+rx,pl[3]+ry
     if tx>=0 and tx<WORLD_TILES_W and ty>=0 and ty<WORLD_TILES_H then occ[ty*64+tx]=true end
    end
   end end
   if rm.items then
    for it in all(rm.items) do
     local tx,ty=pl[2]+it[1],pl[3]+it[2]
     if tx>=0 and tx<WORLD_TILES_W and ty>=0 and ty<WORLD_TILES_H then occ[ty*64+tx]=true end
    end
   end
  end
 end end
 local used={}
 local function _wr(nm,px,py,force)
  local tx,ty=flr(px/8),flr(py/8)
  if tx<0 or tx>=WORLD_TILES_W or ty<0 or ty>=WORLD_TILES_H then return end
  local k=ty*64+tx
  if used[k] then return end
  if not force and occ[k] then return end
  local ni=_cidx(nm) if(ni==0)return
  local is_crop=(nm=="kelp")
  poke(p,is_crop and 2 or 1) poke(p+1,ni)
  poke2(p+2,px) poke2(p+4,py)
  if is_crop then
   poke2(p+6,0)
  else
   poke(p+6,1) poke(p+7,0)
  end
  used[k]=true
  p+=8 c+=1
 end
 local function wk(tx,ty)return not occ[ty*64+tx] and not fget(mget(tx,ty),0)end
 if _sc_mode==0 then
  for ty=0,WORLD_TILES_H-1 do for tx=0,WORLD_TILES_W-1 do
   if wk(tx,ty) and rnd(100)<_sc_dens then _wr(_spick(),tx*8+4,ty*8+4) end
  end end
 elseif _sc_mode==1 then
  local sp={} local pad=_sc_clump_r+2
  for i=1,_sc_clumps do add(sp,{pad+flr(rnd(WORLD_TILES_W-pad*2)),pad+flr(rnd(WORLD_TILES_H-pad*2))}) end
  for ty=0,WORLD_TILES_H-1 do for tx=0,WORLD_TILES_W-1 do
   if wk(tx,ty) then for s in all(sp) do
    if abs(tx-s[1])+abs(ty-s[2])<=_sc_clump_r and rnd(100)<_sc_dens*3 then
     _wr(_spick(),tx*8+4,ty*8+4) break
    end
   end end
  end end
 elseif _sc_mode==2 then
  for i=1,#_rmpl do if _rmpl_on[i] then local pl=_rmpl[i] local rm=_rooms[pl[1]]
   if rm then for ry=0,rm.h-1 do for rx=0,rm.w-1 do
    local tx,ty=pl[2]+rx,pl[3]+ry
    if tx>=0 and tx<WORLD_TILES_W and ty>=0 and ty<WORLD_TILES_H and wk(tx,ty) and rnd(100)<_sc_dens*5 then
     _wr(_spick(),tx*8+4,ty*8+4)
    end
   end end end
  end end
 end
 -- spawn fixed room items
 for i=1,#_rmpl do if _rmpl_on[i] then local pl=_rmpl[i] local rm=_rooms[pl[1]]
  if rm and rm.items then for it in all(rm.items) do
   _wr(it[3],(pl[2]+it[1])*8+4,(pl[3]+it[2])*8+4,true)
  end end
 end end
 poke2(a,c)
 cstore(0x3200,0x3200,p-a,"objdata.p8")
 reload(0x3200,0x3200,0x1100)
end

function apply_rooms()
 for i=1,#_rmpl do if _rmpl_on[i] then local pl=_rmpl[i] local rm=_rooms[pl[1]]
  if rm then for ry=0,rm.h-1 do for rx=0,rm.w-1 do
   local t=rm.tiles[ry*rm.w+rx+1]
   if t and t!=255 then
    local tx,ty=pl[2]+rx,pl[3]+ry
    if(tx>=0 and tx<WORLD_TILES_W and ty>=0 and ty<WORLD_TILES_H)mset(tx,ty,t)
   end
  end end end
 end end
end

----------------------------
-- menu state
----------------------------
menu_idx=1
has_save=false
loading=false
menu_opts=split"new game,load game"

function _init()
 -- splash screen
 for i=0,100 do
  cls(0)
  po("spilledspaghet\n@mielsmiels",10,98,0,9)
  flip()
  if(btn()!=0)break
 end
 poke(0x5f5f,0x10)
 memset(0x5f70,0xff,16)
 cartdata"fishing_save"
 local has_world_save=dget(2)==1
 has_save=dget(0)==1 and has_world_save
 menu_idx=1
 fade()
end

local function _cyc(v,max)
 return (v-1)%max+1
end

local function _mck()
 if(not has_save and menu_idx==2)menu_idx=1
end

function start_game(is_load)
 loading=true

 if is_load then
  -- load game: regenerate map from saved seed
  local seed=flr(dget(1))
  gen_world(seed)
  apply_rooms()
  save_map_to_file()
  dset(6,1)
 else
  -- new game: clear save, generate fresh world
  dset(0,0) dset(1,0) dset(2,0) dset(3,0)
  dset(4,0) dset(5,0) dset(7,0) dset(8,0)
  for i=16,34 do dset(i,0) end
  gen_world()
  apply_rooms()
  save_map_to_file()
  scatter_pickups()
  dset(1, world_seed)
  dset(6,2)
 end

 fade(0,-100,30)
 _tmr_add(30,function() load("fishing.p8") end)
end

function _update60()
 _tmr_upd()
 if(loading)return
 _mck()
 if btnp'2' then
  menu_idx=_cyc(menu_idx-1,2) _mck()
 end
 if btnp'3' then
  menu_idx=_cyc(menu_idx+1,2) _mck()
 end
 if btnp'4' then
  if(menu_idx==1)start_game(false)
  if(menu_idx==2 and has_save)start_game(true)
 end
end

function _draw()
 cls(0)
 po("kelper",30,52)
 for i=1,2 do
  local y=74+(i-1)*10
  local dis=i==2 and not has_save
  local col=dis and 5 or 7
  if i==menu_idx and not dis then
   print(">",25,y,col) col=10
  end
  print(menu_opts[i],32,y,col)
 end
 print("❎ select",8,116,6)
 -- fade effect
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
