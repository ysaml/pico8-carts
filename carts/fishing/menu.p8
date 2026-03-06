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
WORLD_CHUNKS=9
WORLD_CHUNKS_X,WORLD_CHUNKS_Y=WORLD_CHUNKS,WORLD_CHUNKS
WORLD_TILES_W=WORLD_CHUNKS*16
WORLD_TILES_H=WORLD_CHUNKS*16
world_seed=0
tg_pad=4
tg_w,tg_h=WORLD_TILES_W+tg_pad*2,WORLD_TILES_H+tg_pad*2
tg={}
tg_tiles=split'1,2,3,4,5,6,16,17,18,19,20,21,22,22,22'

function _set_world_chunks(n)
 WORLD_CHUNKS=max(1,flr(n or WORLD_CHUNKS))
 WORLD_CHUNKS_X,WORLD_CHUNKS_Y=WORLD_CHUNKS,WORLD_CHUNKS
 WORLD_TILES_W=WORLD_CHUNKS*16
 WORLD_TILES_H=WORLD_CHUNKS*16
 tg_w,tg_h=WORLD_TILES_W+tg_pad*2,WORLD_TILES_H+tg_pad*2
end

_world_edge=3
_fish_min=8 _fish_max=14 _fish_edge=_world_edge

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
_world_chunks=3
_set_world_chunks(_world_chunks)
_cat_n=split"gloves,scissors,hammer,net,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,grinder,kiln,pebble,new_item,kelp_wafer,fish_1,fish_2,fish_3"
_fish_n=split"fish_1,fish_2,fish_3"
_sc_n=split"stone,stick,shell,coral,kelp,kelp_leaf,can,paper,plastic,coral_polyp"
_sc_w=split"5,34,10,5,100,3,33,31,30,1"
_sc_mode=0 _sc_dens=3 _sc_clumps=6 _sc_clump_r=4
_rm_spawn_min=1 _rm_spawn_max=2 _rm_chunk_overlap=1
_rooms={{w=4,h=3,tiles=split"63,63,255,255,255,255,255,255,255,255,63,63",items={},scatter=10},{w=3,h=2,tiles=split"255,63,63,63,63,63",items={},scatter=10},{w=6,h=4,tiles=split"63,255,255,255,255,255,63,63,255,255,255,255,63,63,255,255,255,255,255,255,255,255,255,63",items={},scatter=10},{w=4,h=3,tiles=split"255,63,63,63,63,63,47,63,63,63,63,63",items={},scatter=10},{w=6,h=4,tiles=split"255,63,255,255,255,255,63,63,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,63",items={},scatter=10},{w=6,h=3,tiles=split"63,63,63,63,63,255,63,255,255,63,63,63,63,255,255,255,255,63",items={},scatter=10},{w=5,h=3,tiles=split"255,255,63,63,63,63,63,63,47,255,63,63,255,255,255",items={},scatter=10},{w=5,h=3,tiles=split"255,255,255,255,58,255,255,255,255,58,58,58,255,255,255",items={},scatter=10},{w=4,h=3,tiles=split"58,255,255,255,58,255,255,58,255,255,255,58",items={},scatter=10},{w=6,h=2,tiles=split"58,255,255,255,255,58,255,255,255,255,255,255",items={},scatter=10},{w=8,h=6,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255",items={},scatter=5},{w=10,h=8,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,63,63,255,255,255,255,255,255,255,255,255,63,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,63,255,255,255,255,255,255,255,255,255,63,63,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=5},{w=11,h=9,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,63,255,255,255,255,255,255,255,255,255,63,63,63,255,255,255,255,255,255,255,255,255,63,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,63,63,255,255,255,255,255,255,255,255,63,63,63,255,255,255,255,255,255,255,255,63,63,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=8}}
_rmpl_base={}




function _roll_rooms()
 srand(world_seed+99)
 -- reset working list from base config
 _rmpl={}
 for p in all(_rmpl_base) do
  local ri,tx,ty,ch=p[1],p[2],p[3],p[4]
  local rm=_rooms[ri]
  -- migrate legacy editor placements that were chunk-snapped at chunk origin
  if rm and tx and ty and tx%16==0 and ty%16==0 then
   local gx,gy=flr(tx/16),flr(ty/16)
   tx=mid(_world_edge,gx*16+flr((16-rm.w)/2),WORLD_TILES_W-rm.w-_world_edge)
   ty=mid(_world_edge,gy*16+flr((16-rm.h)/2),WORLD_TILES_H-rm.h-_world_edge)
  end
  add(_rmpl,{ri,tx,ty,ch})
 end
 _rmpl_on={}
 for i=1,#_rmpl do
  add(_rmpl_on, rnd(100)<(_rmpl[i][4] or 100))
 end
 -- scatter: spawn only 1 or 2 rooms from room data, centered in chosen chunk
 local elig={}
 local sw=0
 for ri=1,#_rooms do
  local rm=_rooms[ri]
  if rm.scatter and rm.scatter>0 then
   add(elig,ri)
   sw+=rm.scatter
  end
 end
 if #elig==0 then return end

 local rmin=max(1,flr(_rm_spawn_min or 1))
 local rmax=max(rmin,flr(_rm_spawn_max or rmin))
 local want=rmin+flr(rnd(rmax-rmin+1))
 local chunk_cap=max(1,flr(_rm_chunk_overlap or 1))
 local spawned=0
 local used_room={}
 local chunk_n={}

 local function _cgk(gx,gy)return gx..":"..gy end
 local function _room_chunk(rm,tx,ty)
  local gx=mid(0,flr((tx+flr(rm.w/2))/16),WORLD_CHUNKS_X-1)
  local gy=mid(0,flr((ty+flr(rm.h/2))/16),WORLD_CHUNKS_Y-1)
  return gx,gy,_cgk(gx,gy)
 end

 for j=1,#_rmpl do
  if _rmpl_on[j] then
   local p=_rmpl[j] local pr=_rooms[p[1]]
   if pr then
    local gx,gy,gk=_room_chunk(pr,p[2],p[3])
    chunk_n[gk]=(chunk_n[gk] or 0)+1
   end
  end
 end

 local function _pick_room()
  if sw<=0 then
   return elig[1+flr(rnd(#elig))]
  end
  local r=rnd(sw)
  for ri in all(elig) do
   local rm=_rooms[ri]
   if not used_room[ri] then
    r-=(rm.scatter or 0)
    if r<=0 then return ri end
   end
  end
  for ri in all(elig) do
   if not used_room[ri] then return ri end
  end
  return nil
 end

 for n=1,want do
  local ri=_pick_room()
  if not ri then break end
  local rm=_rooms[ri]
  used_room[ri]=true
  sw-=rm.scatter or 0

  for att=1,80 do
   local gx=flr(rnd(WORLD_CHUNKS_X))
   local gy=flr(rnd(WORLD_CHUNKS_Y))
   local cx=flr((16-rm.w)/2)
   local cy=flr((16-rm.h)/2)
   local jx=min(2,max(0,cx))
   local jy=min(2,max(0,cy))
   local ox=(jx>0) and (flr(rnd(jx*2+1))-jx) or 0
   local oy=(jy>0) and (flr(rnd(jy*2+1))-jy) or 0
    local tx=mid(_world_edge, gx*16+cx+ox, WORLD_TILES_W-rm.w-_world_edge)
    local ty=mid(_world_edge, gy*16+cy+oy, WORLD_TILES_H-rm.h-_world_edge)
    local cgx,cgy,gk=_room_chunk(rm,tx,ty)
    if (chunk_n[gk] or 0)<chunk_cap and tx+rm.w<=WORLD_TILES_W-_world_edge and ty+rm.h<=WORLD_TILES_H-_world_edge then
    local ok=true
    for j=1,#_rmpl do
     if _rmpl_on[j] then
      local p=_rmpl[j] local pr=_rooms[p[1]]
      if pr then
       local pgx,pgy,pgk=_room_chunk(pr,p[2],p[3])
       if pgk!=gk then
        if tx<p[2]+pr.w+2 and tx+rm.w>p[2]-2 and
          ty<p[3]+pr.h+2 and ty+rm.h>p[3]-2 then
        ok=false break
        end
       end
      end
     end
    end
    if ok then
     add(_rmpl,{ri,tx,ty,100})
     add(_rmpl_on,true)
      chunk_n[gk]=(chunk_n[gk] or 0)+1
     spawned+=1
     break
    end
   end
  end
  if spawned>=want then break end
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
 local _blk,_blk_l={},{}
 local function _k(tx,ty)return ty*WORLD_TILES_W+tx end
 local function _inside(tx,ty)
  return tx>=_world_edge and tx<=WORLD_TILES_W-1-_world_edge and ty>=_world_edge and ty<=WORLD_TILES_H-1-_world_edge
 end
 local function _mark_blk(tx,ty)
  if tx<0 or tx>=WORLD_TILES_W or ty<0 or ty>=WORLD_TILES_H then return end
  local k=_k(tx,ty)
  if not _blk[k] then _blk[k]=true add(_blk_l,k) end
 end
 for i=1,#_rmpl do if _rmpl_on[i] then local pl=_rmpl[i] local rm=_rooms[pl[1]]
  if rm then
   -- reserve 1-tile outer ring around each room
   for by=-1,rm.h do
    for bx=-1,rm.w do
     if bx==-1 or bx==rm.w or by==-1 or by==rm.h then
      _mark_blk(pl[2]+bx,pl[3]+by)
     end
    end
   end
   for ry=0,rm.h-1 do for rx=0,rm.w-1 do
    local t=rm.tiles[ry*rm.w+rx+1]
    if t and t!=255 then
     local tx,ty=pl[2]+rx,pl[3]+ry
     if tx>=0 and tx<WORLD_TILES_W and ty>=0 and ty<WORLD_TILES_H then occ[_k(tx,ty)]=true end
    end
   end end
   if rm.items then
    for it in all(rm.items) do
     local tx,ty=pl[2]+it[1],pl[3]+it[2]
     if tx>=0 and tx<WORLD_TILES_W and ty>=0 and ty<WORLD_TILES_H then occ[_k(tx,ty)]=true end
    end
   end
  end
 end end
 local used={}
 local function _wr(nm,px,py,force)
  local tx,ty=flr(px/8),flr(py/8)
  if tx<0 or tx>=WORLD_TILES_W or ty<0 or ty>=WORLD_TILES_H then return end
  if not _inside(tx,ty) then return end
  local k=_k(tx,ty)
  if used[k] then return end
  if not force and (occ[k] or _blk[k]) then return end
  local ni=_cidx(nm) if(ni==0)return
  local is_crop=(nm=="kelp")
  if p+6>0x4300 then return end
  poke(p,is_crop and 2 or 1) poke(p+1,ni)
  poke(p+2,tx) poke(p+3,ty)
  if is_crop then
   poke2(p+4,0)
  else
   poke2(p+4,1)
  end
  used[k]=true
  p+=6 c+=1
 end
 local function wk(tx,ty)
  local k=_k(tx,ty)
  return _inside(tx,ty) and not occ[k] and not _blk[k] and not fget(mget(tx,ty),0)
 end
 local function _wr_fish(px,py)
  local tx,ty=flr(px/8),flr(py/8)
  if tx<_fish_edge or tx>=WORLD_TILES_W-_fish_edge or ty<_fish_edge or ty>=WORLD_TILES_H-_fish_edge then return false end
  local k=_k(tx,ty)
  if used[k] or occ[k] or _blk[k] or fget(mget(tx,ty),0) then return false end
  if p+6>0x4300 then return false end
    local fnm=_fish_n[1+flr(rnd(#_fish_n))]
    local fi=_cidx(fnm)
    if fi==0 then return false end
    poke(p,4) poke(p+1,fi)
  poke(p+2,tx) poke(p+3,ty)
  poke2(p+4,0)
  used[k]=true
  p+=6 c+=1
  return true
 end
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
 -- spawn fish entities
 if WORLD_TILES_W-_fish_edge*2>0 and WORLD_TILES_H-_fish_edge*2>0 then
  local fcnt=_fish_min+flr(rnd(_fish_max-_fish_min+1))
  local fs=0
  for att=1,fcnt*20 do
   if fs>=fcnt then break end
   local tx=_fish_edge+flr(rnd(WORLD_TILES_W-_fish_edge*2))
   local ty=_fish_edge+flr(rnd(WORLD_TILES_H-_fish_edge*2))
   if _wr_fish(tx*8+4,ty*8+4) then fs+=1 end
  end
 end
   -- write reserved room-border blockers for runtime placement checks
   for k in all(_blk_l) do
    if p+6>0x4300 then break end
    local tx,ty=k%WORLD_TILES_W,flr(k/WORLD_TILES_W)
    poke(p,3) poke(p+1,0)
    poke(p+2,tx) poke(p+3,ty)
    poke2(p+4,0)
    p+=6 c+=1
   end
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

function append_room_border_blocks()
 reload(0x3200,0x3200,0x1100,"objdata.p8")
 local a=0x3200
 local n=peek2(a)
 local ptr=a+2
 local ex={}
 local add_l={}
 local function _k(tx,ty)return ty*WORLD_TILES_W+tx end
 local function _need(tx,ty)
  if tx<0 or tx>=WORLD_TILES_W or ty<0 or ty>=WORLD_TILES_H then return end
  local k=_k(tx,ty)
  if ex[k] then return end
  ex[k]=true
  add(add_l,k)
 end
 for i=1,n do
  if peek(ptr)==3 then
  local tx,ty=peek(ptr+2),peek(ptr+3)
   ex[_k(tx,ty)]=true
  end
  ptr+=6
 end
 local added=0
 for i=1,#_rmpl do if _rmpl_on[i] then local pl=_rmpl[i] local rm=_rooms[pl[1]]
  if rm then
   for by=-1,rm.h do for bx=-1,rm.w do
    if bx==-1 or bx==rm.w or by==-1 or by==rm.h then
     _need(pl[2]+bx,pl[3]+by)
    end
   end end
  end
 end end
 for k in all(add_l) do
  if ptr+6>0x4300 then break end
  local tx,ty=k%WORLD_TILES_W,flr(k/WORLD_TILES_W)
  poke(ptr,3) poke(ptr+1,0)
  poke(ptr+2,tx) poke(ptr+3,ty)
  poke2(ptr+4,0)
  ptr+=6
  added+=1
 end
 if added>0 then
  poke2(a,n+added)
  cstore(0x3200,0x3200,ptr-a,"objdata.p8")
 end
 reload(0x3200,0x3200,0x1100)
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
  append_room_border_blocks()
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
