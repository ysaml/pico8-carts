WORLD_SAVE_FILE="@fishing_world.p8d"
WORLD_BUF=0x4300
WORLD_BUF_MAX=0x1d00

world_map={}
world_w,world_h=0,0
world_seed=0

biome_base={[1]=64,[2]=68,[3]=72,[4]=76}
rock_tiles=split"56,57,58,59,60,61,62,63"
ruin_tiles=split"88,89,90,91"

ingr_name_by_id=split"kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can"
ingr_id_by_name={}
for i=1,#ingr_name_by_id do ingr_id_by_name[ingr_name_by_id[i]]=i end
kelp_state_by_id=split"large,medium,small"
kelp_id_by_state={large=1,medium=2,small=3}
fish_state_by_id=split"wander,chase,eat"
fish_id_by_state={wander=1,chase=2,eat=3}

_wptr,_rptr,_ok=0,0,true

function _rr(seed,a,b)
 return abs(sin(seed*0.0007+a*0.131+b*0.173))
end

function _mk_room(sd,bio)
 return {seed=sd,biome_id=bio,is_clean=false,objects={}}
end

function _in_world(x,y)
 return x>=0 and y>=0 and x<world_w and y<world_h
end

function _get_room(x,y)
 if(not _in_world(x,y))return -1
 return world_map[y+1][x+1]
end

function _set_room(x,y,v)
 if(_in_world(x,y))world_map[y+1][x+1]=v
end

function _is_valid(v)
 return v!=-1 and v!=nil
end

function init_world_gen(scale,seed)
 world_seed=seed or flr(rnd'32767')
 local s=max(1,scale or 3)*3
 world_w,world_h=s,s
 world_map={}
 for y=0,s-1 do
  world_map[y+1]={}
  for x=0,s-1 do
   world_map[y+1][x+1]=_mk_room(flr(_rr(world_seed,x*31,y*67)*32767),1+(x+y)%4)
  end
 end
end

function _wb(v)
 if not _ok or _wptr>=WORLD_BUF+WORLD_BUF_MAX then _ok=false return end
 poke(_wptr,mid(0,flr(v),255)) _wptr+=1
end
function _wb16(v) v=mid(0,flr(v),65535) _wb(v%256) _wb(flr(v/256)) end

function _rb() local v=peek(_rptr) _rptr+=1 return v end
function _rb16() local lo=_rb() return lo+_rb()*256 end

function save_world_state()
 if(world_w<=0 or world_h<=0)return false
 _wptr,_ok=WORLD_BUF,true
 _wb(87) _wb(71) _wb(1)
 _wb(world_w) _wb(world_h)
 _wb16(world_seed)
 for y=0,world_h-1 do
  for x=0,world_w-1 do
   local r=_get_room(x,y)
   if not _is_valid(r) then
    _wb(0)
   else
    _wb(1) _wb16(r.seed) _wb(r.biome_id)
    _wb(r.is_clean and 1 or 0)
    local n=min(#r.objects,63)
    _wb(n)
    for i=1,n do
     local o=r.objects[i]
     local lx,ly=mid(0,flr(o.x-x*128),127),mid(0,flr(o.y-y*128),127)
     if o.kind=="fish" then
      _wb(2) _wb(lx) _wb(ly)
      _wb(mid(0,flr((o.hunger or 0)+64),255))
      _wb(fish_id_by_state[o.state or "wander"] or 1)
     else
      _wb(1) _wb(lx) _wb(ly)
      _wb(ingr_id_by_name[o.name or "kelp"] or 1)
      _wb(kelp_id_by_state[o.state or "large"] or 1)
      _wb(o.can_pick and 1 or 0)
     end
    end
   end
  end
 end
 if(not _ok)return false
 local used=_wptr-WORLD_BUF
 cstore(WORLD_BUF,WORLD_BUF,used,WORLD_SAVE_FILE)
 return used
end

function load_world_state()
 local used=flr(dget(5))
 if(used<=0)return false
 reload(WORLD_BUF,WORLD_BUF,used,WORLD_SAVE_FILE)
 _rptr=WORLD_BUF
 if(_rb()!=87 or _rb()!=71)return false
 if(_rb()!=1)return false
 world_w,world_h=_rb(),_rb()
 world_seed=_rb16()
 if(world_w<=0 or world_h<=0)return false
 world_map={}
 for y=0,world_h-1 do
  world_map[y+1]={}
  for x=0,world_w-1 do
   local v=_rb()
   if v==0 then
    world_map[y+1][x+1]=-1
   else
    local r=_mk_room(_rb16(),_rb())
    r.is_clean=_rb()==1
    local n=_rb()
    for i=1,n do
     local k=_rb()
     local lx,ly=_rb(),_rb()
     local wx,wy=x*128+lx,y*128+ly
     if k==2 then
      local hg=_rb()-64
      local st=fish_state_by_id[_rb()] or "wander"
      add(r.objects,{kind="fish",x=wx,y=wy,hunger=hg,state=st})
     else
      local nm=ingr_name_by_id[_rb()] or "kelp"
      local st=kelp_state_by_id[_rb()] or "large"
      local cp=_rb()==1
      add(r.objects,{kind="ingr",name=nm,x=wx,y=wy,state=st,can_pick=cp})
     end
    end
    world_map[y+1][x+1]=r
   end
  end
 end
 return true
end

function _fill_void_room()
 for y=0,47 do for x=0,47 do mset(x,y,56) end end
end

function _gen_base_tiles(room)
 local b=biome_base[room.biome_id] or 64
 for y=0,47 do for x=0,47 do mset(x,y,b+flr(_rr(room.seed,x,y)*3)) end end
end

function _place_deco(room)
 local s=room.seed
 local n=3+flr(_rr(s,1,1)*8)
 for i=1,n do
  local x=4+flr(_rr(s,i,5)*40)
  local y=4+flr(_rr(s,i,7)*40)
  mset(x,y,rock_tiles[1+flr(_rr(s,i,9)*#rock_tiles)])
 end
 if _rr(s,3,3)>0.6 then
  local x0=6+flr(_rr(s,4,4)*36)
  local y0=6+flr(_rr(s,5,5)*36)
  mset(x0,y0,ruin_tiles[1]) mset(x0+1,y0,ruin_tiles[2])
  mset(x0,y0+1,ruin_tiles[3]) mset(x0+1,y0+1,ruin_tiles[4])
 end
end

function snapshot_room_state(rx,ry)
 local r=_get_room(rx,ry)
 if(not _is_valid(r))return
 local ox,oy=rx*128,ry*128
 local nx,ny=(rx+1)*128,(ry+1)*128
 local out={}
 for o in all(objs.ingr) do
  if(o.x>=ox and o.x<nx and o.y>=oy and o.y<ny)add(out,{kind="ingr",name=o.name,x=o.x,y=o.y,state=o.state,can_pick=o.can_pick and 1 or 0})
 end
 for f in all(objs.en) do
  if(f.name=="fish" and f.x>=ox and f.x<nx and f.y>=oy and f.y<ny)add(out,{kind="fish",x=f.x,y=f.y,hunger=f.hunger or 0,state=f.state or "wander"})
 end
 r.objects=out
 r.is_clean=true
end

function _clear_room_entities()
 for o in all(objs.ingr) do delete_registered(o) end
 for e in all(objs.en) do delete_registered(e) end
end

function _spawn_room_objects(room)
 for d in all(room.objects) do
  if d.kind=="ingr" then
   local o=(d.name=="kelp") and create_kelp(d.x,d.y) or spawn_ingr(d.x,d.y,d.name,0)
   if(o and d.state)o.state=d.state
   if(o and d.can_pick!=nil)o.can_pick=d.can_pick==1
  elseif d.kind=="fish" then
   local f=create_fish(d.x,d.y)
   if f then f.hunger=d.hunger or 0 f.state=d.state or "wander" end
  end
 end
end

function _seed_room(r,rx,ry)
 if(#r.objects>0)return
 local s,ox,oy=r.seed,rx*128,ry*128
 for i=1,3 do
  if(_rr(s,i,23)>0.35)add(r.objects,{kind="ingr",name="kelp",x=ox+16+flr(_rr(s,i,17)*96),y=oy+16+flr(_rr(s,i,19)*96),state="large",can_pick=1})
 end
 for i=1,2 do
  if(_rr(s,i,31)>0.25)add(r.objects,{kind="fish",x=ox+16+flr(_rr(s,i,41)*96),y=oy+16+flr(_rr(s,i,53)*96),hunger=0,state="wander"})
 end
 r.is_clean=true
end

function load_room_state(rx,ry)
 local r=_get_room(rx,ry)
 _clear_room_entities()
 if not _is_valid(r) then _fill_void_room() return end
 _gen_base_tiles(r)
 _place_deco(r)
 if(not r.is_clean)_seed_room(r,rx,ry)
 _spawn_room_objects(r)
end
