CHUNK_PX=128
WORLD_CHUNKS_X=3
WORLD_CHUNKS_Y=3
WORLD_PX_W=WORLD_CHUNKS_X*CHUNK_PX
WORLD_PX_H=WORLD_CHUNKS_Y*CHUNK_PX
WORLD_TILES_W=WORLD_CHUNKS_X*16
WORLD_TILES_H=WORLD_CHUNKS_Y*16
map_draw_x,map_draw_y=0,0
world_seed=0
WORLD_STATE_MAGIC=0x4b57
_base_map=nil

function load_map_from_file()
 reload(0x3200,0x3200,WORLD_TILES_W*WORLD_TILES_H,"mapdata.p8")
 _base_map={}
 for y=0,WORLD_TILES_H-1 do
  for x=0,WORLD_TILES_W-1 do
   local v=peek(0x3200+y*WORLD_TILES_W+x)
   mset(x,y,v)
   _base_map[y*WORLD_TILES_W+x+1]=v
  end
 end
 reload(0x3200,0x3200,0x1100)
end

catalog_ensure()
_obj_names,_obj_ids=catalog_names,catalog_ids

function save_world_state()
 save_inv()
 local addr,ptr,mc=0x3200,0x3200,WORLD_TILES_W*WORLD_TILES_H
 poke2(ptr,WORLD_STATE_MAGIC) ptr+=2
 local mnp=ptr ptr+=2
 -- single-pass: speculatively write patches, abort to full if overflow
 local dc,up=0,_base_map and #_base_map==mc
 if up then
  for y=0,WORLD_TILES_H-1 do
   for x=0,WORLD_TILES_W-1 do
    local idx=y*WORLD_TILES_W+x
    local v=mget(x,y)
    if v!=_base_map[idx+1] then
     if ptr+3>0x4300 then up=false break end
     poke2(ptr,idx) poke(ptr+2,v)
     ptr+=3 dc+=1
    end
   end
   if not up then break end
  end
 end
 if not up then
  ptr,dc=mnp+2,mc
  for y=0,WORLD_TILES_H-1 do
   for x=0,WORLD_TILES_W-1 do
    poke(ptr,mget(x,y)) ptr+=1
   end
  end
 end
 poke2(mnp,dc)
 local cp=ptr ptr+=2
 local n=0
 for obj in all(objs.ingr) do
  local ni=_obj_ids[obj.name]
  if ni and ptr+8<=0x4300 then
   local ic=crop_defs[obj.name]!=nil
   poke(ptr,ic and 2 or 1) poke(ptr+1,ni)
   poke2(ptr+2,flr(obj.x)) poke2(ptr+4,flr(obj.y))
   if ic then
    poke2(ptr+6,flr(t-(obj.t0 or 0)))
   else
    poke(ptr+6,obj.can_pick and 1 or 0) poke(ptr+7,0)
   end
   ptr+=8 n+=1
  end
 end
 poke2(cp,n)
 cstore(0x3200,0x3200,ptr-addr,"objdata.p8")
 reload(0x3200,0x3200,0x1100)
end

function load_world_state(skip_inv)
 if not skip_inv then load_inv() end
 reload(0x3200,0x3200,0x1100,"objdata.p8")
 local ptr,mc=0x3200,WORLD_TILES_W*WORLD_TILES_H
 local n,loaded=0,false
 if peek2(ptr)==WORLD_STATE_MAGIC then
  ptr+=2
  local mn=peek2(ptr) ptr+=2
  if mn==mc then
   for y=0,WORLD_TILES_H-1 do
    for x=0,WORLD_TILES_W-1 do
     mset(x,y,peek(ptr)) ptr+=1
    end
   end
   loaded=true
  else
   for i=1,mn do
    local idx=peek2(ptr)
    mset(idx%WORLD_TILES_W,flr(idx/WORLD_TILES_W),peek(ptr+2))
    ptr+=3
   end
   if mn>0 then loaded=true end
  end
 end
 -- hoisted out of both if/else branches (saves duplicate)
 n=peek2(ptr) ptr+=2
 for i=1,n do
  local tp,ni=peek(ptr),peek(ptr+1)
  local ox,oy=peek2(ptr+2),peek2(ptr+4)
  local name=_obj_names[ni]
  if name then
   if tp==2 and crop_defs[name] then
    create_crop(ox,oy,name,t-peek2(ptr+6))
   elseif tp==1 and crop_defs[name] then
    create_crop(ox,oy,name)
   elseif tp==1 then
    local o=spawn_ingr(ox,oy,name,0)
    if(o)o.can_pick=peek(ptr+6)==1
   end
  end
  ptr+=8 loaded=true
 end
 reload(0x3200,0x3200,0x1100)
 return loaded
end