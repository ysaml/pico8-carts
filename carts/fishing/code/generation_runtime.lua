-- constants
WORLD_CHUNKS_X,WORLD_CHUNKS_Y=1,1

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