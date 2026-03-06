-- constants
CHUNK_PX=128
WORLD_CHUNKS=3
WORLD_CHUNKS_X,WORLD_CHUNKS_Y=3,3
WORLD_PX_W,WORLD_PX_H=384,384
WORLD_TILES_W=48
WORLD_TILES_H=48
catalog_ensure()

function load_map_from_file()
 reload(0x3200,0x3200,WORLD_TILES_W*WORLD_TILES_H,"mapdata.p8")
 for y=0,WORLD_TILES_H-1 do
  for x=0,WORLD_TILES_W-1 do
   mset(x,y,peek(0x3200+y*WORLD_TILES_W+x))
  end
 end
 reload(0x3200,0x3200,0x1100)
end