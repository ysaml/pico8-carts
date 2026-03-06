-- constants
WORLD_CHUNKS_X,WORLD_CHUNKS_Y=1,1
WORLD_TILES_W,WORLD_TILES_H=16,16

function load_map_from_file()
 reload(0x3200,0x3200,WORLD_TILES_W*WORLD_TILES_H,"mapdata.p8")
 for y=0,WORLD_TILES_H-1 do
  for x=0,WORLD_TILES_W-1 do
   local v=peek(0x3200+y*WORLD_TILES_W+x)
   mset(x,y,v)
  end
 end
 reload(0x3200,0x3200,0x1100)
end