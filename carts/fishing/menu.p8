pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- kelper
-- made by spilledspaghet
-- communicates with fishing.p8 via cartdata
-- handles world generation and saves map to mapdata.p8

function po(t,x,y,c,oc,ob)
 local h="0123456789abcdef"
 local s="\f"..sub(h,(c or 7)+1,(c or 7)+1)
 if oc then
  s=s.."\^o"..sub(h,oc+1,oc+1)..(ob or "ff")
 end
 ?s..t,x or 2,y or 121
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
WORLD_CHUNKS_X,WORLD_CHUNKS_Y=1,1
WORLD_TILES_W,WORLD_TILES_H=16,16
world_seed=0
tg_pad=4
tg_w,tg_h=WORLD_TILES_W+tg_pad*2,WORLD_TILES_H+tg_pad*2
tg={}
tg_tiles=split'1,2,3,4,5,6,16,17,18,19,20,21,22,22,22'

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
end_world_chunks=1

_world_chunks=9
_cat_n=split"gloves,scissors,hammer,net,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,grinder,kiln,pebble,new_item,kelp_wafer,fish_1,fish_2,fish_3,fish_4,fish_5,fish_6,fish_7,fish_8,wood_wall,trashbin,seagrass,seagrass_leaf,driftwood,oil_drum,urchin,urchin_roe,clam,clam_meat,pearl,anemone,anemone_petal,sea_glass,fertilizer,fish_food,fish_treat,watering_wand,scrub_brush,cookpot,composter,filter_tank,fish_pen,sea_stew,kelp_noodles,roe_cake,bin,fish_9,fish_dead,bubble_wand,compost_bin,kelp_block"
_sc_n=split"stone,stick,shell,coral,kelp,kelp_leaf,can,paper,plastic,coral_polyp"
_sc_w=split"5,34,10,5,100,3,33,31,30,1"
_sc_mode=0 _sc_dens=3 _sc_clumps=6 _sc_clump_r=4
_fish_min=1 _fish_max=1 _fish_edge=1
_rooms={{w=15,h=15,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,62,60,60,255,255,255,255,255,255,255,255,255,255,255,62,62,58,255,255,255,255,255,255,255,255,255,62,255,255,58,60,45,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,255,255,255,255,255,255,255,61,61,61,255,255,255,255,255,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=41},{w=16,h=15,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,62,62,255,255,255,255,255,255,255,62,61,255,255,255,255,62,62,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,45,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,255,255,255,255,255,255,255,255,255,255,62,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=16,h=13,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,60,255,255,255,255,255,255,255,255,255,255,255,255,255,61,45,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,255,255,60,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,62,255,255,255,255,60,61,255,255,255,255,255,255,255,255,62,62,255,255,255,255,61,62,62,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=16,h=14,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,60,61,255,255,255,255,255,255,255,255,255,255,255,255,255,60,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,62,62,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,45,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,62,62,58,255,255,255,255,255,255,255,255,255,255,255,255,62,62,58,58,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=15,h=11,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,61,255,255,255,255,58,62,62,255,255,255,255,255,255,255,255,255,255,255,58,58,62,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,62,62,62,62,62,255,255,255,255,62,62,255,255,255,255,255,255,45,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=16,h=11,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,255,255,255,58,58,62,62,62,62,255,255,255,255,255,255,255,255,255,255,62,62,255,255,45,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=16,h=11,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,45,61,61,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=14,h=12,tiles=split"255,255,255,62,61,255,255,255,255,255,255,255,255,255,255,255,62,45,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,60,60,255,255,255,255,255,255,255,255,255,255,255,255,60,60,255,255,255,255,255,255,255,255,255,58,255,255,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=10},{w=14,h=12,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,61,60,255,255,255,255,255,255,255,255,255,255,255,61,60,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,62,255,255,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,255,255,45,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=5},{w=16,h=10,tiles=split"255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,61,60,62,62,255,255,255,255,255,255,255,255,255,255,255,255,60,255,45,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,58,58,255,255,255,255,255,255,255,255,255,255,255,255,61,61,58,58,255,255,62,255,255,255,255,255,255,255,255,255,255,255,255,255,255",items={},scatter=8}}
_rmpl_base={}


function _roll_rooms()
--  srand(world_seed+99)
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
 -- scatter: spawn exactly 1 room from room data, centered in chosen chunk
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
   r-=(rm.scatter or 0)
   if r<=0 then return ri end
  end
  return elig[#elig]
 end

 local function _ensure_one_room()
  local has=false
  for j=1,#_rmpl do
   if _rmpl_on[j] then has=true break end
  end
  if has or #_rooms==0 then return end
  local fri=(#elig>0 and _pick_room()) or 1
  local frm=_rooms[fri]
  if not frm then return end
  local tx=mid(_world_edge,flr((WORLD_TILES_W-frm.w)/2),WORLD_TILES_W-frm.w-_world_edge)
  local ty=mid(_world_edge,flr((WORLD_TILES_H-frm.h)/2),WORLD_TILES_H-frm.h-_world_edge)
  add(_rmpl,{fri,tx,ty,100})
  add(_rmpl_on,true)
 end

 local ri=_pick_room()
 if not ri then
  _ensure_one_room()
  return
 end
 local rm=_rooms[ri]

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
   if tx+rm.w<=WORLD_TILES_W-_world_edge and ty+rm.h<=WORLD_TILES_H-_world_edge then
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
    break
   end
  end
 end
 _ensure_one_room()
end

function _cidx(nm)
 for i=1,#_cat_n do if(_cat_n[i]==nm)return i end return 0
end

function _spick()
 local tot=0 for w in all(_sc_w) do tot+=w end
 local r=rnd(tot) for i=1,#_sc_n do r-=_sc_w[i] if(r<=0)return _sc_n[i] end
 return _sc_n[#_sc_n]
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
menu_opts=split"new game,credits"

function _init()
 for i=0,100 do
  cls(0)
  po("spilledspaghet\n@mielsmiels",10,98,7,0)
  flip()
  if(btn()!=0)break
 end
 poke(0x5f5f,0x10)
 memset(0x5f70,0xff,16)
 cartdata"fishing_save"
 local has_world_save=dget(2)==1
 has_save=dget(0)==1 and has_world_save
 ensure_bg_map()load_map_from_file()
 menu_idx=1
 fade()
end
function load_map_from_file()
 reload(0x3200,0x3200,256,"mapdata.p8")
 for y=0,15 do
  for x=0,15 do
   local v=peek(0x3200+y*16+x)
   mset(x,y,v)
  end
 end
 reload(0x3200,0x3200,0x1100)
end
local function _cyc(v,max)
 return (v-1)%max+1
end


function _map_loaded()
 for i=0,WORLD_TILES_W*WORLD_TILES_H-1 do
  if peek(0x2000+i)>0 then return true end
 end
 return false
end

function ensure_bg_map()
 memset(0x2000,0,WORLD_TILES_W*WORLD_TILES_H)
 reload(0x2000,0x3200,WORLD_TILES_W*WORLD_TILES_H,"mapdata.p8")
 if not _map_loaded() then
  gen_world()
  apply_rooms()
  save_map_to_file()
 end
end

function start_game(is_load)
 loading=true
  -- new game: clear save, generate fresh world
  dset(0,0) dset(1,0) dset(2,0) dset(3,0)
  dset(4,0) dset(5,0) dset(7,0) dset(8,0)
  for i=16,34 do dset(i,0) end


 fade(0,-100,30)
 _tmr_add(30,function()   
  gen_world()
  apply_rooms()
  save_map_to_file()
  dset(1, world_seed)
  dset(6,2)
  load("fishing.p8") 
end)
end

function _update60()
 _tmr_upd()
 if(loading)return
 if btnp'4' and btnp'5' then
 start_game(false)
 end
end
local delay  = 0.08   -- seconds between each character
local bob    = 4      -- vertical amplitude
local sway   = 1.5    -- horizontal amplitude  
local speed  = 0.8      -- overall animation speed
local tints  = {8,9,10,11,12,13}  -- per-char base colors


function outlined_spr(s,x,y,w,h,oc,tc)
  for c=1,15 do pal(c,oc) end
  spr(s,x+2,y+2,  w,h)
  spr(s,x+2,  y,w,h)
  spr(s,x,  y+2,w,h)
  pal()
pal(15,0) 
  pal(7,tc)
  spr(s,x,y,w,h)
pal()
end
function _draw()
 cls(0)
 map(0,0,0,0,WORLD_TILES_W,WORLD_TILES_H)
     for y = 0, 18, 2 do
        for x = 0, 18, 1.2 do
            local wx, wy =   x * 8,   y * 8
            p = sin((time() - wx * .01 - wy * .02) * .2)
            if (p < .8) fillp(ˇ) if (p > .5) rectfill(wx, wy, wx + 15, wy + 15, 13)
        end
    end
    camera(0,0 )
    fillp()
 -- recolor white to black for outline  
-- in _draw():
-- in _draw():
local ix,iy,ic = 0,0,0
for i=0,5 do
  local phase = t()*speed - i*delay
  local x     = 16*(i+1) + sin(phase*1.3)*sway
  local y     = 56       + sin(phase)*bob
  local tc    = tints[(flr(t()*3+i)%#tints)+1]  -- slow color cycle, offset per char

  outlined_spr(80+i*2, x, y, 2, 2, 0, tc)
end
-- in _draw():
wobble_text("press ❎+🅾️ to start", 84)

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

function wobble_text(str, cy)
  local cw = 6                    -- pico-8 char width
  local sx = 64 - (#str * cw) / 2  -- centered x

  for i=1,#str do
    local ch    = sub(str,i,i)
    local phase = t()*speed - (i-1)*delay
    local x     = sx + (i-1)*cw + sin(phase)
    local y     = cy + sin(phase)*1.2

    -- main char
    if ch != " " then
    po(ch, x, y,7,12,"5a")
    end
  end
end

__gfx__
00000000cccccccc6d6ccccddddcdcccdcdddcdc6d6ccccddcdddcdccccccccc00ff0000000ffff0000000f0000ffff00000000000ffff0000ffff0000000000
00000000ccccccccccccccccdccccccccccccccccccccccccccccccccccccccc0f67ff0000f7777f00000f4f00f6666f005445000f666df00fd7d7f000504500
00000000ccccccccccccccc6cccccccddcccccccccccccc6dcccccccccccccccf6fd67f000f6777f00fff44f00f8888f05454450f66666dff7e7e7ef04333350
00000000ccccccccddccccccdcccccccdcccccccddccccccdcccccccccccccccf6f6df7f0f67666f0f44244f0f27788f04244240f66666dff7e7e7ef03633630
00000000cccccccccdddccdddccccccdcccccccccdddccddccccccccccccccccf6666f6f0f7777f000f444f00f2288f004442440fd666ddff7e7e7ef05366350
00000000ccccccccdccccccccccccccddcccccccdcccccccdcccccccccccccccf66667dff66766f00f224f00f28828f002444420fddddddfffdedeff00566500
00000000cccccccc6ccccccccccccccccccccccc6cccccccccccccccccccccccf66667dff6766f00f424f000f8888f00002225000fddddf0feededef00066000
00000000ccccccccdddccc6dcdcdddcdccccccccdddccc6dcccccccccccccccc0f0666f0f6666f00f44f0000f6666f000000000000ffff000ffffff000000000
dddcdccccc3c3cccdcdddcdccdcccdccddcdcddc66556655555555555555555500000ff0000ffff0000000000000000000000000000000000000000004f99f40
dcccccccccc3ccc3ccccccccccdcdcdcdccccccd555555555555555555555555000ffbbf00f4444f0030b30000000000005045000030b3000030b300499999f4
cccccccd3c333c3cdccccccccdcdcdcdccdccdcd65555555555555555555555500fbb3bf0f3b5bbf036bb350033033000433335003bbbb3003bbbb30999f9999
dcccccccccc3c3ccdcccccccdcdcdddcdccddccc5555555555555555555555550fbb3bbff3b3bb5f06bb3bf03b73b730036336300b7bb7b00b7bb7b04f999f94
dccccccd3c3c333ccccccccccccdcdcccccddccc655555555555555555555555f3b133f0fb3bb3bf0335bbb03b33b3300536635003b77b3003b77b3024444442
cccccccdc3c3c3c3dcccccccdcdddcdcdcdccdcd655555555555555555555555f3134f00f3535bf00fbb5b3003b73b7300566500003773000037730095522529
cccccccccc3c3c3ccccccccccccdcccddccccccc555555555555555555555555f434f000f4444f0000bbb30003bb3bb300066000000770000007700049aaaa94
cdcdddcdc3ccc3ccccccccccccdcdcccddcdccdd5555555555555555555555550fff00000ffff000000330000033033000000000000000000000000004444440
000000000000000000000000000ff000000ff000000000000000000000000000cccccccc6d6ccccddddcdcccdcdddcdc6d6ccccddcdddcdcccccccccdcdddcdc
00000000000000000000000000f77f0000f77f00000000000000000000000000ccccccccccccccccdccccccccccccccccccccccccccccccccccccccccccccccc
000ff0000000000000ffff000f7777f00f7777f0000ff0000000000000000000ccccccccccccccc6cccccccddcccccccccccccc6dcccccccccccccccdccccccc
00f77f00000ff0000f7777f0f777777ff777777f00f77f0000000000000ff000ccccccccddccccccdcccccccdcccccccddccccccdcccccccccccccccdccccccc
0f7777f000f77f00f777777f0f7777f00f7777f00f7777f000ffff0000f77f00cccccccccdddccdddccccccdcccccccccdddccddcccccccccccccccccccccccc
f777777f0f7777f00f7777f000f77f0000f77f00f777777f0f7777f00f7777f0ccccccccdccccccccccccccddcccccccdcccccccdcccccccccccccccdccccccc
0f7777f0f777777f00f77f0000f77f00000ff0000f7777f0f777777ff7777770cccccccc6ccccccccccccccccccccccc6ccccccccccccccccccccccccccccccc
0f7ff7f00f7777f000f77f00000ff0000000000000f77f00f777777ff7777770ccccccccdddccc6dcdcdddcdccccccccdddccc6dcccccccccccccccccccccccc
00000000000ff000000ff0000000000000000000000000000000000000000000cccccccc6d6ccccddddcdcccdcdddcdc6d6ccccddcdddcdcccccccccdcdddcdc
0000000000f77f0000f77f00000000000000000000000000000000000f7777f0ccccccccccccccccdccccccccccccccccccccccccccccccccccccccccccccccc
000ff0000f7777f00f777f0000000000000000000000000000000000f777777fccccccccccccccc6cccccccddcccccccccccccc6dcccccccccccccccdccccccc
00f77f00f777777f0f7777f0000ff000000000000000000000000000f777777fccccccccddccccccdcccccccdcccccccddccccccdcccccccccccccccdccccccc
0f7777f00f7777f0f777777f00f77f00000000000000000000000000f777777fcccccccccdddccdddccccccdcccccccccdddccddcccccccccccccccccccccccc
f777777ff77fff7ff77777f00f7777f0000000000000000000000000f777777fccccccccdccccccccccccccddcccccccdcccccccdcccccccccccccccdccccccc
0f7777f00ff000f00fff7f00f777777f0000000000000000000000000f7777f0cccccccc6ccccccccccccccccccccccc6ccccccccccccccccccccccccccccccc
0f7ff7f0000000000000f0000f7777f000000000000000000000000000000000ccccccccdddccc6dcdcdddcdccccccccdddccc6dcccccccccccccccccccccccc
6c66c6cc6c666c6ccccccccc66cc66cc6c66c6cc6d666c66cccccccc66cc66cccccccccc6cc66ccc66cc66cc66cc66cc6d6ccccd6c666c6ccccccccc66cc66cc
ccccccccccccccccccccccccccccccccccccccccdcccccddcccccccccccccccccccccccc66ccc666cccccccccccccccccccccccccccccccccccccccccccccccc
ccccccc66ccccccccccccccc6ccccccccccccc666ccccddccccccccc6cccccccccccccccc6666ccc6ccccccc6cccccccccccccc66ccccccccccccccc6ccccccc
ccccccc66cccccccccccccccccccccccccccc66c6ccccccccccccccccccccccccccccccc666cc666ccccccccccccccccddcccccc6ccccccccccccccccccccccc
cccccccccccccccccccccccc6ccccccccccccccccccccccccccccccc6ccccccccccccccc6cccc6666ccccccc6ccccccccdddccddcccccccccccccccc6ccccccc
ccccccc66ccccccccccccccc6ccccccccc66ccc66ccddccccccccccc6ccccccccccccccc6666cccc6ccccccc6cccccccdccccccc6ccccccccccccccc6ccccccc
ccccccc6ccccccccccccccccccccccccc66cccc6ccddcccdcccccccccccccccccccccccccc6cc6cccccccccccccccccc6ccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccc6cccccd6cccccccccccccccccccccccc66666666ccccccccccccccccdddccc6dcccccccccccccccccccccccc
0ff0000000000ff0000fffffff0000000ff00000000000000ff000fffffff00000ffffff000000000ff00000fffff00000000000000000000000000000000000
f33fff000000f33f00f3333333ff0ff0f33f000000000000f33f0f5333333f000f333333f000ff00f33fff0f33333f0000000000000000000000000000000000
f33333f00000f33f0f3333333333f33ff333f00000000000f333f555333333f0f33333333fff33f0f33333f5333333f000000000000000000000000000000000
0f33333f0000f33ff333fffff333333f0f33f000000000000f33f35fffff333f333ffff3355333f00f3333555fff333f00000000000000000000000000000000
f333f335f0ff333ff33ff555fff333f00f33f000000000000f33333f0000f33f333fffff55333f00f333f335f000f33f00000000000000000000000000000000
f33f0f55ff3333f0f333ff555f0fff000f33f0000000000000f333f00000f33ff333555ffffff000f33f0fff0000f33f00000000000000000000000000000000
f333fffff3333f000f3333f53f000000f333f00000000000000ffff00000f33f0f333533f0000000f333ff00ffff333f00000000000000000000000000000000
0f3333f3333ff00000f333333f000000f33f00000000000000ff333f000f333f00ffff33f00000000f3333ff333333f000000000000000000000000000000000
f5f3333333f0000000fff333f0000000f33f0000000000000f333335fff333f000f33553f0000000f5f3333333333f0000000000000000000000000000000000
f55ff333ffff00000f55ffff00000000f33ffffff0000000f3333f5553333f000f33335f000fff00f55ff3333ffff00000000000000000000000000000000000
f35f0fff5533f000f335f0000fffff00f33f55333f000000f33ff0f53333f000f333fff00ff333f0f35f0ffff55f000000000000000000000000000000000000
f333f0f553333f00f33f0000f33333f0f333f55333f00ff0f33f000fffff0000f33f000ff333333ff333f0f55533f00000000000000000000000000000000000
0f333f0ffff333f0f333ffff3333333f0f333fff333ff33ff33f000000000000f333fff53333f33f0f333f0fff333f0000000000000000000000000000000000
00f33f00000f333f0f33333333fff33f00f33355f333333ff333f000000000000f33335553ff0ff000f33f0000f333f000000000000000000000000000000000
00f33f000000f33f00f333333f000ff0000f33355f3333f00f33f0000000000000f33335ff00000000f33f00000f33f000000000000000000000000000000000
000ff00000000ff0000ffffff00000000000fffff0ffff0000ff000000000000000fffff00000000000ff0000000ff0000000000000000000000000000000000
__label__
ss3s3sssdddsdsssdsdddsdsdsdddsdsdsdddsdsssssssssdsdddsdsssssssssss3s3sssss3s3sssss3s3sssss3s3sssss3s3sssdsdddsdsdsdddsdsss3s3sss
sss3sss3dssssssssssssssssssssssssssssssssssssssssssssssssssssssssss3sss3sss3sss3sss3sss3sss3sss3sss3sss3sssssssssssssssssss3sss3
3s333s3ssssssssddsssssssdsssssssdsssssssssssssssdsssssssssssssss3s333s3s3s333s3s3s333s3s3s333s3s3s333s3sdsssssssdsssssss3s333s3s
sss3s3ssdsssssssdsssssssdsssssssdsssssssssssssssdssssssssssssssssss3s3sssss3s3sssss3s3sssss3s3sssss3s3ssdsssssssdssssssssss3s3ss
3s3s333sdssssssdssssssssssssssssssssssssssssssssssssssssssssssss3s3s333s3s3s333s3s3s333s3s3s333s3s3s333sssssssssssssssss3s3s333s
s3s3s3s3sssssssddsssssssdsssssssdsssssssssssssssdssssssssssssssss3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3dsssssssdssssssss3s3s3s3
ss3s3s3sssssssssssssssssssssssssssssssssssssssssssssssssssssssssss3s3s3sss3s3s3sss3s3s3sss3s3s3sss3s3s3sssssssssssssssssss3s3s3s
s3sss3sssdsdddsdsssssssssssssssssssssssssssssssssssssssssssssssss3sss3sss3sss3sss3sss3sss3sss3sss3sss3sssssssssssssssssss3sss3ss
dddsdsssdsdddsdsssssssssmdmssssdmdmssssddsdddsdsss3s3sssss3s3sssss3s3sssdsdddsdsdsdddsdsdsdddsdsdsdddsdsss3s3sssss3s3sssdsdddsds
dssssssssssssssssssssssssssssssssssssssssssssssssss3sss3sss3sss3sss3sss3sssssssssssssssssssssssssssssssssss3sss3sss3sss3ssssssss
sssssssddssssssssssssssssssssssmsssssssmdsssssss3s333s3s3s333s3s3s333s3sdsssssssdsssssssdsssssssdsssssss3s333s3s3s333s3sdsssssss
dsssssssdsssssssssssssssddssssssddssssssdssssssssss3s3sssss3s3sssss3s3ssdsssssssdsssssssdsssssssdssssssssss3s3sssss3s3ssdsssssss
dssssssdsssssssssssssssssdddssddsdddssddssssssss3s3s333s3s3s333s3s3s333sssssssssssssssssssssssssssssssss3s3s333s3s3s333sssssssss
sssssssddsssssssssssssssdsssssssdsssssssdssssssss3s3s3s3s3s3s3s3s3s3s3s3dsssssssdsssssssdsssssssdssssssss3s3s3s3s3s3s3s3dsssssss
ssssssssssssssssssssssssmsssssssmsssssssssssssssss3s3s3sss3s3s3sss3s3s3sssssssssssssssssssssssssssssssssss3s3s3sss3s3s3sssssssss
sdsdddsdssssssssssssssssdddsssmddddsssmdsssssssss3sss3sss3sss3sss3sss3sssssssssssssssssssssssssssssssssss3sss3sss3sss3ssssssssss
dsdddsdsssssssssssssssssdddsdsssss3s3sssdddsdsssdddsdsssss3s3sssdsdddsdsss3s3sssdsdddsdsdsdddsdsss3s3sssssssssssss3s3sssdsdddsds
ssssssssssssssssssssssssdssssssssss3sss3dsssssssdssssssssss3sss3sssssssssss3sss3sssssssssssssssssss3sss3sssssssssss3sss3ssssssss
dssssssssssssssssssssssssssssssd3s333s3ssssssssdsssssssd3s333s3sdsssssss3s333s3sdsssssssdsssssss3s333s3sssssssss3s333s3sdsssssss
dsssssssssssssssssssssssdssssssssss3s3ssdsssssssdssssssssss3s3ssdssssssssss3s3ssdsssssssdssssssssss3s3sssssssssssss3s3ssdsssssss
ssssssssssssssssssssssssdssssssd3s3s333sdssssssddssssssd3s3s333sssssssss3s3s333sssssssssssssssss3s3s333sssssssss3s3s333sssssssss
dssssssssssssssssssssssssssssssds3s3s3s3sssssssdsssssssds3s3s3s3dssssssss3s3s3s3dsssssssdssssssss3s3s3s3sssssssss3s3s3s3dsssssss
ssssssssssssssssssssssssssssssssss3s3s3sssssssssssssssssss3s3s3sssssssssss3s3s3sssssssssssssssssss3s3s3sssssssssss3s3s3sssssssss
sssssssssssssssssssssssssdsdddsds3sss3sssdsdddsdsdsdddsds3sss3sssssssssss3sss3sssssssssssssssssss3sss3sssssssssss3sss3ssssssssss
ssssssssdddsdsssmdmssssddsdddsdsss3s3sssdsdddsdsdsdddsdsdsdddsdsss3s3sssss3s3sssdsdddsdsdsdddsdsdsdddsdsss3s3sssss3s3sssss3s3sss
ssssssssdssssssssssssssssssssssssss3sss3sssssssssssssssssssssssssss3sss3sss3sss3sssssssssssssssssssssssssss3sss3sss3sss3sss3sss3
sssssssssssssssdsssssssmdsssssss3s333s3sdsssssssdsssssssdsssssss3s333s3s3s333s3sdsssssssdsssssssdsssssss3s333s3s3s333s3s3s333s3s
ssssssssdsssssssddssssssdssssssssss3s3ssdsssssssdsssssssdssssssssss3s3sssss3s3ssdsssssssdsssssssdssssssssss3s3sssss3s3sssss3s3ss
ssssssssdssssssdsdddssddssssssss3s3s333sssssssssssssssssssssssss3s3s333s3s3s333sssssssssssssssssssssssss3s3s333s3s3s333s3s3s333s
sssssssssssssssddsssssssdssssssss3s3s3s3dsssssssdsssssssdssssssss3s3s3s3s3s3s3s3dsssssssdsssssssdssssssss3s3s3s3s3s3s3s3s3s3s3s3
ssssssssssssssssmsssssssssssssssss3s3s3sssssssssssssssssssssssssss3s3s3sss3s3s3sssssssssssssssssssssssssss3s3s3sss3s3s3sss3s3s3s
sssssssssdsdddsddddsssmdsssssssss3sss3sssssssssssssssssssssssssss3sss3sss3sss3sssssssssssssssssssssssssss3sss3sss3sss3sss3sss3ss
ss3s3sssss3s3sssss3s3sssss3s3sssdsdddsdsdsdddsdssdsssdssss3s3sssss3s3sssss3s3sssdsdddsdsss3s3sssss3s3sssdsdddsdsdsdddsdsss3s3sss
sss3sss3sss3sss3sss3sss3sss3sss3ssssssssssssssssssdsdsdssss3sss3sss3sss3sss3sss3sssssssssss3sss3sss3sss3sssssssssssssssssss3sss3
3s333s3s3s333s3s3s333s3s3s333s3sdsssssssdssssssssdsdsdsd3s333s3s3s333s3s3s333s3sdsssssss3s333s3s3s333s3sdsssssssdsssssss3s333s3s
sss3s3sssss3s3sssss3s3sssss3s3ssdsssssssdsssssssdsdsdddssss3s3sssss3s3sssss3s3ssdssssssssss3s3sssss3s3ssdsssssssdssssssssss3s3ss
3s3s333s3s3s333s3s3s333s3s3s333ssssssssssssssssssssdsdss3s3s333s3s3s333s3s3s333sssssssss3s3s333s3s3s333sssssssssssssssss3s3s333s
s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3dsssssssdsssssssdsdddsdss3s3s3s3s3s3s3s3s3s3s3s3dssssssss3s3s3s3s3s3s3s3dsssssssdssssssss3s3s3s3
ss3s3s3sss3s3s3sss3s3s3sss3s3s3ssssssssssssssssssssdsssdss3s3s3sss3s3s3sss3s3s3sssssssssss3s3s3sss3s3s3sssssssssssssssssss3s3s3s
s3sss3sss3sss3sss3sss3sss3sss3ssssssssssssssssssssdsdssss3sss3sss3sss3sss3sss3sssssssssss3sss3sss3sss3sssssssssssssssssss3sss3ss
dsdddsdsdsdddsdsdsdddsdsss3s3sssdsdddsdsdsdddsdsdsdddsdssdsssdssdsdddsdsdsdddsdsdsdddsdsss3s3sssss3s3sssdsdddsdsdsdddsdsss3s3sss
sssssssssssssssssssssssssss3sss3ssssssssssssssssssssssssssdsdsdssssssssssssssssssssssssssss3sss3sss3sss3sssssssssssssssssss3sss3
dsssssssdsssssssdsssssss3s333s3sdsssssssdsssssssdssssssssdsdsdsddsssssssdsssssssdsssssss3s333s3s3s333s3sdsssssssdsssssss3s333s3s
dsssssssdsssssssdssssssssss3s3ssdsssssssdsssssssdsssssssdsdsdddsdsssssssdsssssssdssssssssss3s3sssss3s3ssdsssssssdssssssssss3s3ss
ssssssssssssssssssssssss3s3s333ssssssssssssssssssssssssssssdsdssssssssssssssssssssssssss3s3s333s3s3s333sssssssssssssssss3s3s333s
dsssssssdsssssssdssssssss3s3s3s3dsssssssdsssssssdsssssssdsdddsdsdsssssssdsssssssdssssssss3s3s3s3s3s3s3s3dsssssssdssssssss3s3s3s3
ssssssssssssssssssssssssss3s3s3ssssssssssssssssssssssssssssdsssdssssssssssssssssssssssssss3s3s3sss3s3s3sssssssssssssssssss3s3s3s
sssssssssssssssssssssssss3sss3ssssssssssssssssssssssssssssdsdssssssssssssssssssssssssssss3sss3sss3sss3sssssssssssssssssss3sss3ss
dsdddsdsdsdddsdsdsdddsdsss3s3sssdsdddsdsdsdddsdssdsssdssdsdddsdsdsdddsdsss3s3sssss3s3sssdsdddsdsdsdddsdsdsdddsdsdsdddsdsss3s3sss
sssssssssssssssssssssssssss3sss3ssssssssssssssssssdsdsdssssssssssssssssssss3sss3sss3sss3sssssssssssssssssssssssssssssssssss3sss3
dsssssssdsssssssdsssssss3s333s3sdsssssssdssssssssdsdsdsddsssssssdsssssss3s333s3s3s333s3sdsssssssdsssssssdsssssssdsssssss3s333s3s
dsssssssdsssssssdssssssssss3s3ssdsssssssdsssssssdsdsdddsdsssssssdssssssssss3s3sssss3s3ssdsssssssdsssssssdsssssssdssssssssss3s3ss
ssssssssssssssssssssssss3s3s333ssssssssssssssssssssdsdssssssssssssssssss3s3s333s3s3s333ssssssssss0000sss0000000sssssssss3s3s333s
dsssssssdsssssssdssssssss3s3s3s3dsssssssdsssssssdsdddsdsdsssssssdssssssss3s3s3s3s00000000sssssss0330000033333000dssssssss3s3s3s3
ssssssssssssssssssssssssss3s3s3ssssssssssssssssssssdsssdssssssssssssssssss3s3s3s0333333000s0000s03333305333333000sssssssss3s3s3s
sssssssssssssssssssssssss3sss3ssssssssssssssssssssdsdssssssssss0000s0000000003s03333333300033000003333555000333000sssssss3sss3ss
ss3s3sssdsdddsdsss3s3sssdsdddsdsdsdddsdssdsssdsssdsssdssss3s3s0330005333333000s333000033553330000333033500000330003s3sssss3s3sss
sss3sss3sssssssssss3sss3ssssssssssssssssssdsdsd0000sdsdssss3ss0333055533333300033300000553330000033000000000033000s3sss3sss3sss3
3s333s3sdsssssss3s333s3sdsssssssdssssssssdsdsd033000sdsd3s333s0033035000003330003335550000000000033300000000333000333s3s3s333s3s
sss3s3ssdsssssss0000s3ssdsss0000d000000000dsdd0333000ddssss3s3003333300000033000033353300000000s003333003333330000s3s3sssss3s3ss
3s3s333ssssssss03300000ssss03300033333330000000033000dss3s3s3330033300000003300000000330000000ss0503333333333000003s333s3s3s333s
s3s3s3s3dssssss033333000dss03300333333333303300033000sdss3s3s3s000000000s30330000033553000ssssss055003333000000003s3s3s3s3s3s3s3
ss3s3s3ssssssss0033333000ss03303330000033333300033000ssdss3s3s3s00333000s0333000033335000000000s0350000005500000ss3s3s3sss3s3s3s
s3sss3sssssssss03330335000033303300555000333000333000ssss3sss3s033333500033300003330000000333000033300055533000ss3sss3sss3sss3ss
dsdddsdsss3s3ss03300055003333003330055500000000330000sssss3s3s03333055533330000033000000333333000033300000333000ss3s3sssdddsdsss
sssssssssss3sss03330000033330000333305300000000330000ss3sss3ss033000053333000000333000533330330000033000000333000ss3sss3dsssssss
dsssssss3s333s3003333033330000000333333000000003300000000s333s033000000000000030033335553000000000033000000033000s333s3ssssssssd
dssssssssss3s3s050333333300000000003330000ssss033055333000s3s30330000000000003s000333350000000000s000000ds0000000ss3s3ssdsssssss
ssssssss3s3s333055003330000000s05500000000ssss033305533300000003330000000000333s00000000000000003s000000dss000000s3s333sdssssssd
dssssssss3s3s3s035000005533000033500000000000000333000333003300033000ssss3s3s3s3d0000000000ssssss3s00003ssss0000s3s3s3s3sssssssd
ssssssssss3s3s3033300055333300033000000333330000033355033333300000000sssss3s3s3sss0000000sssssssss3s3s3sssssssssss3s3s3sssssssss
sssssssss3sss3s003330000003330033300003333333000003335503333000000000ssss3sss3sssssssssssssssssss3sss3sssdsdddsds3sss3sssdsdddsd
ss3s3sssdsdddsd000330000000333003333333300033000000000000000000000003sssdsdddsdsdsdddsdsdsdddsdsdddsdsssss3s3sssdddsdsssssssssss
sss3sss3ssssssss00330000000033000333333000000000s000000000000003sss3sss3ssssssssssssssssssssssssdssssssssss3sss3dsssssssssssssss
3s333s3sdsssssss3000000sds00000000000000000000003s0000000000003s3s333s3sdsssssssdsssssssdssssssssssssssd3s333s3ssssssssdssssssss
sss3s3ssdssssssss000000sdss000000000000000s0000ssss3s3sssss3s3sssss3s3ssdsssssssdsssssssdsssssssdssssssssss3s3ssdsssssssssssssss
3s3s333sssssssss3s00003sssss0000300000000s3s333s3s3s333s3s3s333s3s3s333sssssssssssssssssssssssssdssssssd3s3s333sdssssssdssssssss
s3s3s3s3dssssssss3s3s3s3dssssssss3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3dsssssssdsssssssdssssssssssssssds3s3s3s3sssssssdssssssss
ss3s3s3sssssssssss3s3s3sssssssssss3s3s3sss3s3s3sss3s3s3sss3s3s3sss3s3s3sssssssssssssssssssssssssssssssssss3s3s3sssssssssssssssss
s3sss3sssssssssss3sss3sssssssssss3sss3sss3sss3sss3sss3sss3sss3sss3sss3sssssssssssssssssssssssssssdsdddsds3sss3sssdsdddsdssssssss
dsdddsdsss3s3sssdsdddsdsdsdddsdsdsdddsdsss3s3sssdsdddsdsss3s3sssss3s3sssdsdddsdsdsdddsdsdsdddsdsdddsdsssss3s3sssssssssssdsdddsds
sssssssssss3sss3sssssssssssssssssssssssssss3sss3sssssssssss3sss3sss3sss3ssssssssssssssssssssssssdsssssssssd3dsd3dsdsdsdsdsdsdsds
dsssssss3s333s3sdsssssssdsssssssdsssssss3s333s3sdsssssss3s333s3s3s333s3sdsssssssdsssssssdssssssssssssssd3d333d3ssdsssdssddsssdss
dssssssssss3s3ssdsssssssdsssssssdssssssssss3s3ssdssssssssss3s3sssss3s3ssdsssssssdsssssssdsssssssdssssssssss3s3ssssssssssdsssssss
ssssssss3s3s333sssssssssssssssssssssssss3s3s333sssssssss3s3s333s3s3s333sssssssssssssssssssssssssdssssssd3s3s333sssssssssssssssss
dssssssss3s3s3s3dsssssssdsssssssdssssssss3s3s3s3dssssssss3s3s3s3s3s3s3s3dsssssssdsssssssdssssssssssssssds3d3d3d3dsdsdsdsdsdsdsds
ssssssssss3s3s3sssssssssssssssssssssssssss3s3s3sssssssssss3s3s3sss3s3s3ssssssssssssssssssssssssssssssssssd3s3d3ssdsssdsssdsssdss
sssssssss3sss3sssssssssssssssssssssssssss3sss3sssssssssss3sss3sss3sss3sssssssssssssssssssssssssssdsdddsds3sss3ssssssssssssssssss
ss3s3sssss3s3sssssssssssss3s3sssss3s3sssdsdddsdsss3s3sssss3s3sssdddsdsssdddsdsssss3s3sssdddsdsssss3s3sssssssssssdsdddsdsdsdddsds
sss3sss3sss3sss3sssssssssss3sss3sss3sss3sssssssssss3sss3sss3sss3dsssssssdssssssssss3sss3dssssssssss3sss3ssdsdsdsdsdsdsdsdsdsdsds
3s333s3s3s333s3sssssssss3s333s3s3s333s3sdsssssss3s333s3s3s333s3ssssssssdsssssssd3s333s3ssssssssd3s333s3ssdsssdssddsssdssddsssdss
sss3s3sssss3s3sssssssssssss3s3sssss3s3ssdssssssssss3s3sssss3s3ssdsssssssdssssssssss3s3ssdssssssssss3s3ssssssssssdsssssssdsssssss
3s3s333s3s3s333sssssssss3s3s333s3s3s333sssssssss3s3s333s3s3s333sdssssssddssssssd3s3s333sdssssssd3s3s333sssssssssssssssssssssssss
s3s3s3s3s3s3s3s3sssssssss3s3s3s3s3s3s3s3dssssssss3s3s3s3s3s3s3s3sssssssdsssssssds3s3s3s3sssssssds3s3s3s3ssdsdsdsdsdsdsdsdsdsdsds
ss3s3s3sss3s3s3sssssssssss3s3s3sss3s3s3sssssssssss3s3s3sss3s3s3sssssssssssssssssss3s3s3sssssssssss3s3s3ssdsssdsssdsssdsssdsssdss
s3sss3sss3sss3sssssssssss3sss3sss3sss3sssssssssss3sss3sss3sss3sssdsdddsdsdsdddsds3sss3sssdsdddsds3sss3ssssssssssssssssssssssssss
dsdddsdsdsdddsdsss3s3sssss3s3sssss3s3sssss3s3sssdsdddsdsss3s3sssdddsdsssss3s3sssdddsdsssdddsdsssdsdddsdsdsdddsdsssssssssdsdddsds
sssssssssssssssssss3sss3sss3sss3sss3sss3sss3sss3sssssssssss3sss3dsssdsdsdsd3dsd3dsdsdsdsdsdsdsdsdsdsdsdsdsdsdsdsssssssssssssssss
dsssssssdsssssss3s333s3s3s333s3s3s333s3s3s333s3sdsssssss3s333s3ssssssdsd3d333d3ssdsssdsdsdsssdsdddsssdssddsssdssssssssssdsssssss
dsssssssdssssssssss3s3sssss3s3sssss3s3sssss3s3ssdssssssssss3s3ssdssssssssss3s3ssdsssssssdsssssssdsssssssdsssssssssssssssdsssssss
ssssssssssssssss3s3s333s3s3s333s3s3s333s3s3s333sssssssss3s3s333sdssssssd3s3s333sdssssssddssssssdssssssssssssssssssssssssssssssss
dsssssssdssssssss3s3s3s3s3s3s3s3s3s3s3s3s3s3s3s3dssssssss3s3s3s3ssssdsddd3d3d3d3dsdsdsdddsdsdsdddsdsdsdsdsdsdsdsssssssssdsssssss
ssssssssssssssssss3s3s3sss3s3s3sss3s3s3sss3s3s3sssssssssss3s3s3ssssssdsssd3s3d3ssdsssdsssdsssdsssdsssdsssdsssdssssssssssssssssss
sssssssssssssssss3sss3sss3sss3sss3sss3sss3sss3sssssssssss3sss3sssdsdddsds3sss3sssdsdddsdsdsdddsdssssssssssssssssssssssssssssssss
dsdddsdsss3s3sssdsdddsdsss3s3sssdsdddsdsss3s3sssdddsdsssss3s3sssdddsdsssdddsdsssss3s3sssdsdddsdsdsdddsdsssssssssssssssssssssssss
sssssssssss3sss3sssssssssss3sss3sssssssssss3sss3dssssssssss3sss3dsssdsdsdsdsdsdsdsd3dsd3dsdsdsdsdsdsdsdsdsdsdsdsssssssssssssssss
dsssssss3s333s3sdsssssss3s333s3sdsssssss3s333s3ssssssssd3s333s3ssssssdsdsdsssdsd3d333d3sddsssdssddsssdsssdsssdssssssssssssssssss
dssssssssss3s3ssdssssssssss3s3ssdssssssssss3s3ssdssssssssss3s3ssdsssssssdssssssssss3s3ssdsssssssdsssssssssssssssssssssssssssssss
ssssssss3s3s333sssssssss3s3s333sssssssss3s3s333sdssssssd3s3s333sdssssssddssssssd3s3s333sssssssssssssssssssssssssssssssssssssssss
dssssssss3s3s3s3dssssssss3s3s3s3dssssssss3s3s3s3sssssssds3s3s3s3ssssdsdddsdsdsddd3d3d3d3dsdsdsdsdsdsdsdsdsdsdsdsssssssssssssssss
ssssssssss3s3s3sssssssssss3s3s3sssssssssss3s3s3sssssssssss3s3s3ssssssdsssdsssdsssd3s3d3ssdsssdsssdsssdsssdsssdssssssssssssssssss
sssssssss3sss3sssssssssss3sss3sssssssssss3sss3sssdsdddsds3sss3sssdsdddsdsdsdddsds3sss3ssssssssssssssssssssssssssssssssssssssssss
dsdddsdsss3s3sssss3s3sssdsdddsdsss3s3sssdddsdsssss3s3sssss3s3sssss3s3sssdddsdsssdsdddsdsdsdddsdsdsdddsdsdsdddsdsdsdddsdsdsdddsds
sssssssssss3sss3sss3sss3sssssssssss3ssd3dsdsdsdsdsd3dsd3dsd3dsd3dsd3dsd3dsssssssssssssssssssssssssssssssssssssssssssssssssssssss
dsssssss3s333s3s3s333s3sdsssssss3s333s3ssdsssdsd3d333d3s3d333d3s3d333d3ssssssssddsssssssdsssssssdsssssssdsssssssdsssssssdsssssss
dssssssssss3s3sssss3s3ssdssssssssss3s3ssdssssssssss3s3sssss3s3sssss3s3ssdsssssssdsssssssdsssssssdsssssssdsssssssdsssssssdsssssss
ssssssss3s3s333s3s3s333sssssssss3s3s333sdssssssd3s3s333s3s3s333s3s3s333sdssssssdssssssssssssssssssssssssssssssssssssssssssssssss
dssssssss3s3s3s3s3s3s3s3dssssssss3s3s3d3dsdsdsddd3d3d3d3d3d3d3d3d3d3d3d3dssssssddsssssssdsssssssdsssssssdsssssssdsssssssdsssssss
ssssssssss3s3s3sss3s3s3sssssssssss3s3s3ssdsssdsssd3s3d3ssd3s3d3ssd3s3d3sssssssssssssssssssssssssssssssssssssssssssssssssssssssss
sssssssss3sss3sss3sss3sssssssssss3sss3sssdsdddsds3sss3sss3sss3sss3sss3sssdsdddsdssssssssssssssssssssssssssssssssssssssssssssssss
dsdddsdsdsdddsdsdsdddsdsss3s3sssss3s3sssss3s3sssdddsdsssss3s3sssdddsdsssdsdddsdsdsdddsdsssssssssdsdddsdsdsdddsdsdsdddsdsdddsdsss
sssssssssssssssssssssssssss3sss3sss3ssd3dsd3dsd3dsdsdsdsdsd3dsd3dsdsdsdsdsssssssssssssssssssssssssssssssssssssssssssssssdsssssss
dsssssssdsssssssdsssssss3s333s3s3s333s3s3d333d3ssdsssdsd3d333d3ssdsssdsddsssssssdsssssssssssssssdsssssssdsssssssdssssssssssssssd
dsssssssdsssssssdssssssssss3s3sssss3s3sssss3s3ssdssssssssss3s3ssdsssssssdsssssssdsssssssssssssssdsssssssdsssssssdsssssssdsssssss
ssssssssssssssssssssssss3s3s333s3s3s333s3s3s333sdssssssd3s3s333sdssssssdssssssssssssssssssssssssssssssssssssssssssssssssdssssssd
dsssssssdsssssssdssssssss3s3s3s3s3s3s3d3d3d3d3d3dsdsdsddd3d3d3d3dsdsdsdddsssssssdsssssssssssssssdsssssssdsssssssdssssssssssssssd
ssssssssssssssssssssssssss3s3s3sss3s3s3ssd3s3d3ssdsssdsssd3s3d3ssdsssdssssssssssssssssssssssssssssssssssssssssssssssssssssssssss
sssssssssssssssssssssssss3sss3sss3sss3sss3sss3sssdsdddsds3sss3sssdsdddsdsssssssssssssssssssssssssssssssssssssssssssssssssdsdddsd

