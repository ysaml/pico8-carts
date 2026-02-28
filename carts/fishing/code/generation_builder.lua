-- single-pass world gen: noise + radial falloff
function init_world_gen(scale,seed)
 world_seed=seed or flr(rnd'32767')
 local s=max(1,scale or 3)*3
 world_w,world_h=s,s
 world_map={}
 local c=s*.5
 for y=0,s-1 do
  local row={}
  world_map[y+1]=row
  -- [opt] hoist dy: saves s divisions per outer iteration
  local dy=(y-c)/c
  local dy2=dy*dy
  for x=0,s-1 do
   local n=_rr(world_seed,x*37+y*91,x*13+y*7)
   local dx=(x-c)/c
   if n>dx*dx+dy2-.3 then
    -- [opt] removed r.objects={}: _mk_room already sets objects={}
    local r=_mk_room(flr(n*32767),1+flr(_rr(world_seed,flr(x/3)*7,flr(y/3)*13)*4))
    _seed_room(r,x,y)
    row[x+1]=r
   else
    row[x+1]=-1
   end
  end
 end
end