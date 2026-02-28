-- single-pass world generation: noise + radial falloff
-- replaces multi-pass (carve/edges/hollow) approach
function init_world_gen(scale,seed)
 world_seed=seed or flr(rnd'32767')
 local s=max(1,scale or 3)*3
 world_w,world_h=s,s
 world_map={}
 local c=s*.5
 for y=0,s-1 do
  world_map[y+1]={}
  for x=0,s-1 do
   local n=_rr(world_seed,x*37+y*91,x*13+y*7)
   local dx,dy=(x-c)/c,(y-c)/c
   if n>dx*dx+dy*dy-.3 then
    local sd=flr(n*32767)
    local r=_mk_room(sd,1+flr(_rr(world_seed,flr(x/3)*7,flr(y/3)*13)*4))
    r.objects={}
    _seed_room(r,x,y)
    world_map[y+1][x+1]=r
   else
    world_map[y+1][x+1]=-1
   end
  end
 end
end
