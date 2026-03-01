CHUNK_PX=128
WORLD_CHUNKS_X=8
WORLD_CHUNKS_Y=4
WORLD_PX_W=WORLD_CHUNKS_X*CHUNK_PX
WORLD_PX_H=WORLD_CHUNKS_Y*CHUNK_PX
WORLD_TILES_W=WORLD_CHUNKS_X*16
WORLD_TILES_H=WORLD_CHUNKS_Y*16
map_draw_x,map_draw_y=0,0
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
   -- squared rnd biases low, gives smooth low-to-mid terrain
   local v=0
   -- rare hard spike to max (tunable: lower = rarer)
   if rnd(1)<0.5 then v=15 
   else v=flr(rnd(1)^3*16)
   end
   tg[y][x]=v
  end
 end
 -- more smoothing passes = softer gradients around spikes
 for i=1,5 do
  for y=1,tg_h-2 do
   for x=1,tg_w-2 do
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

function init_world_gen(seed)
 world_seed=seed or flr(rnd(32767))
 _tg_make(world_seed)
 _tg_write_world()
end

function snapshot_room_state(cx,cy)
 return
end

function load_room_state(cx,cy)
 return
end

function save_world_state()
 return 0
end

function load_world_state()
 return false
end

crop_defs={kelp={grow=2000,stages=3,food=true,fruit="kelp_leaf"},coral={grow=2500,stages=3,food=true,fruit="coral_polyp"}}
crop_stage_names=split"small,medium,large"
function crop_stage(t0,g)return min(1+flr((t-t0)/g),3)end
function crop_state(t0,d)local s=crop_stage(t0,d.grow)return crop_stage_names[s],s>=d.stages end
