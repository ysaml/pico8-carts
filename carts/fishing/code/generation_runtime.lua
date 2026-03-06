-- constants
CHUNK_PX=128
WORLD_CHUNKS=3
WORLD_CHUNKS_X,WORLD_CHUNKS_Y=WORLD_CHUNKS,WORLD_CHUNKS
WORLD_PX_W,WORLD_PX_H=WORLD_CHUNKS*CHUNK_PX,WORLD_CHUNKS*CHUNK_PX
WORLD_TILES_W=WORLD_CHUNKS*16
WORLD_TILES_H=WORLD_CHUNKS*16
WORLD_STATE_MAGIC=0x4b57

-- state
map_draw_x,map_draw_y=0,0
world_seed=0
_base_map=nil
catalog_ensure()
_obj_names,_obj_ids=catalog_names,catalog_ids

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

function save_world_state()
 save_inv()
 local tw,mc=WORLD_TILES_W,WORLD_TILES_W*WORLD_TILES_H
 local ptr=0x3200
 poke2(ptr,WORLD_STATE_MAGIC) ptr+=2
 local mnp=ptr ptr+=2
 local dc,bp=0,_base_map and #_base_map==mc
 if bp then
  for i=0,mc-1 do
   if mget(i%tw,i\tw)!=_base_map[i+1] then dc+=1 end
  end
 end
 local full=not bp or mnp+2+dc*3>0x4300
 if(full)dc=mc
 for i=0,mc-1 do
  local v=mget(i%tw,i\tw)
  if full then poke(ptr,v) ptr+=1
  elseif v!=_base_map[i+1] then poke2(ptr,i) poke(ptr+2,v) ptr+=3 end
 end
 poke2(mnp,dc)
 local cp=ptr ptr+=2
 local n=0
 local function wo(tp,obj)
  local ni=_obj_ids[obj.name]
  if ni and ptr+6<=0x4300 then
   poke(ptr,tp) poke(ptr+1,ni)
   poke(ptr+2,flr(obj.x/8)) poke(ptr+3,flr(obj.y/8))
   poke2(ptr+4,tp==2 and flr(t-(obj.t0 or 0)) or (obj.can_pick and 1 or 0))
   ptr+=6 n+=1
  end
 end
 for obj in all(objs.ingr) do wo(crop_defs[obj.name] and 2 or 1,obj) end
 for obj in all(objs.en) do
  if obj.is_fish and ptr+6<=0x4300 then
   local fi=_obj_ids[obj.name] or 0
   poke(ptr,4) poke(ptr+1,fi)
   poke(ptr+2,flr(obj.x/8)) poke(ptr+3,flr(obj.y/8))
   poke2(ptr+4,0) ptr+=6 n+=1
  end
 end
 poke2(cp,n)
 cstore(0x3200,0x3200,ptr-0x3200,"objdata.p8")
 reload(0x3200,0x3200,0x1100)
end

function load_world_state(skip_inv)
 if(not skip_inv)load_inv()
 reload(0x3200,0x3200,0x1100,"objdata.p8")
 local tw,mc=WORLD_TILES_W,WORLD_TILES_W*WORLD_TILES_H
 local ptr,loaded=0x3200,false
 if peek2(ptr)==WORLD_STATE_MAGIC then
  ptr+=2
  local mn=peek2(ptr) ptr+=2
  if mn==mc then
   for i=0,mc-1 do mset(i%tw,i\tw,peek(ptr)) ptr+=1 end
   loaded=true
  else
   for i=1,mn do
    local idx=peek2(ptr)
    mset(idx%tw,idx\tw,peek(ptr+2)) ptr+=3
   end
   if(mn>0)loaded=true
  end
 end
 local n=peek2(ptr) ptr+=2
 for i=1,n do
  local tp=peek(ptr)
  local name=_obj_names[peek(ptr+1)]
  local ox,oy=peek(ptr+2)*8+4,peek(ptr+3)*8+4
  local ex=peek2(ptr+4)
  ptr+=6 loaded=true
  if tp==4 then create_fish(ox,oy,name)
  elseif name then
   if tp==2 then create_crop(ox,oy,name,t-ex)
   elseif tp==1 then
    if crop_defs[name] then create_crop(ox,oy,name)
    else local o=spawn_o(ox,oy,name,0) if(o)o.can_pick=ex==1 end
   end
  end
 end
 reload(0x3200,0x3200,0x1100)
 return loaded
end