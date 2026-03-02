CHUNK_PX=128
WORLD_CHUNKS_X=3
WORLD_CHUNKS_Y=3
WORLD_PX_W=WORLD_CHUNKS_X*CHUNK_PX
WORLD_PX_H=WORLD_CHUNKS_Y*CHUNK_PX
WORLD_TILES_W=WORLD_CHUNKS_X*16
WORLD_TILES_H=WORLD_CHUNKS_Y*16
map_draw_x,map_draw_y=0,0
world_seed=0

-- load map tiles from mapdata.p8 (written by menu cart)
function load_map_from_file()
 -- read packed tile data into sfx scratch area
 reload(0x3200, 0x3200, WORLD_TILES_W*WORLD_TILES_H, "mapdata.p8")
 for y=0,WORLD_TILES_H-1 do
  for x=0,WORLD_TILES_W-1 do
   mset(x, y, peek(0x3200 + y*WORLD_TILES_W + x))
  end
 end
 -- restore sfx data from cart rom
 reload(0x3200, 0x3200, 0x1100)
end

-- object name table (must match _inv_names in inventory.lua)
_obj_names=split"gloves,scissors,hammer,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,pebble,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest"
_obj_ids={}
for i=1,#_obj_names do _obj_ids[_obj_names[i]]=i end

-- save all placed objects to objdata.p8
-- format: [2 bytes count] then [8 bytes per object]
-- per object: type(1), name_idx(1), x(2), y(2), extra(2)
-- type 1=ingredient, type 2=crop
function save_world_state()
 local addr=0x3200
 local ptr=addr+2
 local count=0
 for obj in all(objs.ingr) do
  local ni=_obj_ids[obj.name]
  if ni then
   local is_crop=crop_defs[obj.name]!=nil
   poke(ptr, is_crop and 2 or 1)
   poke(ptr+1, ni)
   poke2(ptr+2, flr(obj.x))
   poke2(ptr+4, flr(obj.y))
   if is_crop then
    poke2(ptr+6, flr(t-(obj.t0 or 0)))
   else
    poke(ptr+6, obj.can_pick and 1 or 0)
    poke(ptr+7, 0)
   end
   ptr+=8
   count+=1
  end
 end
 poke2(addr, count)
 cstore(0x3200, 0x3200, ptr-addr, "objdata.p8")
 -- restore sfx from cart rom
 reload(0x3200, 0x3200, 0x1100)
end

-- load placed objects from objdata.p8
function load_world_state()
 reload(0x3200, 0x3200, 0x1100, "objdata.p8")
 local addr=0x3200
 local count=peek2(addr)
 if count<=0 then
  reload(0x3200, 0x3200, 0x1100)
  return false
 end
 local ptr=addr+2
 for i=1,count do
  local tp=peek(ptr)
  local ni=peek(ptr+1)
  local ox=peek2(ptr+2)
  local oy=peek2(ptr+4)
  local name=_obj_names[ni]
  if name and tp==2 and crop_defs[name] then
   local dt=peek2(ptr+6)
   create_crop(ox, oy, name, t-dt)
  elseif name and tp==1 then
   local cp=peek(ptr+6)==1
   local o=spawn_ingr(ox, oy, name, 0)
   if(o)o.can_pick=cp
  end
  ptr+=8
 end
 -- restore sfx from cart rom
 reload(0x3200, 0x3200, 0x1100)
 return true
end

crop_defs={kelp={grow=2000,stages=3,food=true,fruit="kelp_leaf"},coral={grow=2500,stages=3,food=true,fruit="coral_polyp"}}
crop_stage_names=split"small,medium,large"
function crop_stage(t0,g)return min(1+flr((t-t0)/g),3)end
function crop_state(t0,d)local s=crop_stage(t0,d.grow)return crop_stage_names[s],s>=d.stages end
