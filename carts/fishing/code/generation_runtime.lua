WORLD_SAVE_FILE="@fishing_world.p8d"
WORLD_BUF=0x4300
WORLD_BUF_MAX=0x1d00

world_map={}
world_w,world_h=0,0
world_seed=0

-- [opt] table literals: no split() string parse, fewer tokens
biome_base={64,68,72,76}
rock_tiles={56,57,58,59,60,61,62,63}
ruin_tiles={96,97,98,99,100,101,102,103}

ingr_name_by_id=split"kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,pebble,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,rare_find"
ingr_id_by_name={}
for i=1,#ingr_name_by_id do ingr_id_by_name[ingr_name_by_id[i]]=i end
fish_state_by_id=split"wander,chase,eat"
fish_id_by_state={wander=1,chase=2,eat=3}

crop_defs={}
for d in all(split2d("kelp,2000,3,kelp_leaf|coral,2500,3,coral_polyp"))do
  crop_defs[d[1]]={grow=d[2],stages=d[3],food=true,fruit=d[4]}
end
crop_stage_names=split"small,medium,large"
crop_stage_ids={small=1,medium=2,large=3}

function crop_stage(t0,grow)
 return min(1+flr((t-t0)/grow),3)
end

function crop_state(t0,def)
 local s=crop_stage(t0,def.grow)
 return crop_stage_names[s],s>=def.stages
end

_wptr,_rptr=0,0

function _rr(seed,a,b)
 return abs(sin(seed*0.0007+a*0.131+b*0.173))
end

function _mk_room(sd,bio)
 return {seed=sd,biome_id=bio,is_clean=false,fish_n=0,objects={}}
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
 -- [opt] inline _rr: eliminate s*s function calls, precompute ws*0.0007
 local ws=world_seed*0.0007
 for y=0,s-1 do
  local row={}
  world_map[y+1]=row
  local sy=y*67*0.173
  for x=0,s-1 do
   row[x+1]=_mk_room(flr(abs(sin(ws+x*31*0.131+sy))*32767),1+(x+y)%4)
  end
 end
end

-- [opt] _wb: removed _ok per-call check and mid() clamp.
-- overflow is checked once per room in save loop instead.
-- _wb16: direct poke with band/shr instead of two _wb() calls.
function _wb(v) poke(_wptr,v) _wptr+=1 end
function _wb16(v) poke(_wptr,band(v,0xff)) poke(_wptr+1,shr(v,8)) _wptr+=2 end

-- [opt] _rb16: inline two peek calls, avoids two _rb() call overheads
function _rb() local v=peek(_rptr) _rptr+=1 return v end
function _rb16() local v=peek(_rptr)+peek(_rptr+1)*256 _rptr+=2 return v end

function save_world_state()
 if(world_w<=0 or world_h<=0)return false
 _wptr=WORLD_BUF
 local _end=WORLD_BUF+WORLD_BUF_MAX
 _wb(87) _wb(71) _wb(3)
 _wb(world_w) _wb(world_h)
 _wb16(world_seed)
 -- [opt] localize hot lookup table
 local iid=ingr_id_by_name
 for y=0,world_h-1 do
  for x=0,world_w-1 do
   -- [opt] overflow check per room, not per byte
   if(_wptr>=_end)return false
   local r=_get_room(x,y)
   if not _is_valid(r) then
    _wb(0)
   else
    _wb(1) _wb16(r.seed) _wb(r.biome_id)
    _wb(r.is_clean and 1 or 0)
    _wb(min(r.fish_n or 0,15))
    local n=min(#r.objects,63)
    _wb(n)
    local ox,oy=x*128,y*128
    for i=1,n do
     local o=r.objects[i]
     local lx=mid(0,flr(o.x-ox),127)
     local ly=mid(0,flr(o.y-oy),127)
     if o.kind=="crop" then
      _wb(lx) _wb(ly)
      _wb(128+(iid[o.name] or 1))
      _wb16(o.t0 or 0)
     else
      local pk=(iid[o.name or "kelp"] or 1)*2
        +(o.can_pick and 1 or 0)
      _wb(lx) _wb(ly) _wb(pk)
     end
    end
   end
  end
 end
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
 local _sv=_rb()
 if(_sv!=2 and _sv!=3)return false
 world_w,world_h=_rb(),_rb()
 world_seed=_rb16()
 if(world_w<=0 or world_h<=0)return false
 world_map={}
 -- [opt] localize hot lookup
 local nid=ingr_name_by_id
 -- [opt] precompute sv2 branch outside loops
 local sv2=_sv==2
 for y=0,world_h-1 do
  local row={}
  world_map[y+1]=row
  local ox=y*128  -- note: used as y-offset for objects below
  for x=0,world_w-1 do
   local v=_rb()
   if v==0 then
    row[x+1]=-1
   else
    local r=_mk_room(_rb16(),_rb())
    r.is_clean=_rb()==1
    r.fish_n=_rb()
    local n=_rb()
    local xo,yo=x*128,ox
    for i=1,n do
     local lx,ly,pk=_rb(),_rb(),_rb()
     if pk>=128 then
      add(r.objects,{kind="crop",name=nid[pk-128] or "kelp",
       x=xo+lx,y=yo+ly,t0=_rb16()})
     else
      -- [opt] hoist sv2 branch: use precomputed bool
      local nm=nid[(sv2 and shr(pk,3) or shr(pk,1))] or "kelp"
      add(r.objects,{kind="ingr",name=nm,
       x=xo+lx,y=yo+ly,can_pick=band(pk,1)==1})
     end
    end
    row[x+1]=r
   end
  end
 end
 return true
end

-- [opt] memset per row: 48 calls vs 2304 mset calls
function _fill_void_room()
 for y=0,47 do memset(0x2000+y*128,56,48) end
end

-- [opt] poke to map memory directly (equiv to mset, no fn call overhead)
--       inline _rr: eliminate 2304 fn calls
--       precompute seed*0.0007 and y*0.173 outside inner loop:
--       saves 48*48=2304 multiplications
function _gen_base_tiles(room)
 local b=biome_base[room.biome_id] or 64
 local rs=room.seed*0.0007
 for y=0,47 do
  local row=0x2000+y*128
  local sy=y*0.173
  for x=0,47 do
   poke(row+x, b+flr(abs(sin(rs+x*0.131+sy))*3))
  end
 end
end

function _place_deco(room)
 local s=room.seed
 local n=3+flr(_rr(s,1,1)*8)
 local rt=rock_tiles
 local rn=#rt
 for i=1,n do
  local x=4+flr(_rr(s,i,5)*40)
  local y=4+flr(_rr(s,i,7)*40)
  mset(x,y,rt[1+flr(_rr(s,i,9)*rn)])
 end
 if _rr(s,3,3)>0.6 then
  local x0=6+flr(_rr(s,4,4)*36)
  local y0=6+flr(_rr(s,5,5)*36)
  -- [opt] unpack ruin_tiles to locals
  local r1,r2,r3,r4=ruin_tiles[1],ruin_tiles[2],ruin_tiles[3],ruin_tiles[4]
  mset(x0,y0,r1) mset(x0+1,y0,r2)
  mset(x0,y0+1,r3) mset(x0+1,y0+1,r4)
 end
end

function snapshot_room_state(rx,ry)
 local r=_get_room(rx,ry)
 if(not _is_valid(r))return
 local ox,oy=rx*128,ry*128
 local nx,ny=(rx+1)*128,(ry+1)*128
 local out,fc={},#all(get_room_objs"en")
 local cd=crop_defs
 for o in all(objs.ingr) do
  if o.x>=ox and o.x<nx and o.y>=oy and o.y<ny then
   if cd[o.name] then
    add(out,{kind="crop",name=o.name,x=o.x,y=o.y,t0=o.t0 or 0})
   else
    add(out,{kind="ingr",name=o.name,x=o.x,y=o.y,state=o.state,can_pick=o.can_pick and 1 or 0})
   end
  end
 end
 r.objects=out
 r.fish_n=fc
 r.is_clean=true
end

function _clear_room_entities()
 for o in all(objs.ingr) do delete_registered(o) end
 for e in all(objs.en) do delete_registered(e) end
end

function _spawn_room_objects(room,rx,ry)
 local ox,oy=rx*128,ry*128
 for d in all(room.objects) do
  if d.kind=="crop" then
   create_crop(d.x,d.y,d.name,d.t0 or 0)
  elseif d.kind=="ingr" then
   local o=spawn_ingr(d.x,d.y,d.name,0)
   if(o and d.state)o.state=d.state
   if(o and d.can_pick!=nil)o.can_pick=d.can_pick==1
  end
 end
 -- [opt] inline _rr for fish: precompute rs outside loop
 local rs=room.seed*0.0007
 for i=1,room.fish_n or 0 do
  local ai=i*0.131
  create_fish(
   ox+16+flr(abs(sin(rs+ai+41*0.173))*96),
   oy+16+flr(abs(sin(rs+ai+53*0.173))*96))
 end
end

function _seed_room(r,rx,ry)
 if(#r.objects>0)return
 local s,ox,oy=r.seed,rx*128,ry*128
 -- [opt] consolidate 5 loops into 1, localize _rr
 local rr=_rr
 local fc=0
 for i=1,3 do
  if(rr(s,i,23)>0.35)add(r.objects,{kind="crop",name="kelp",x=ox+16+flr(rr(s,i,17)*96),y=oy+16+flr(rr(s,i,19)*96),t0=0})
  if i<=2 then
   if(rr(s,i,25)>0.5)add(r.objects,{kind="crop",name="coral",x=ox+16+flr(rr(s,i,27)*96),y=oy+16+flr(rr(s,i,29)*96),t0=0})
   if(rr(s,i,33)>0.5)add(r.objects,{kind="ingr",name="stone",x=ox+8+flr(rr(s,i,35)*112),y=oy+8+flr(rr(s,i,37)*112),can_pick=0})
   if(rr(s,i,39)>0.45)add(r.objects,{kind="ingr",name="shell",x=ox+8+flr(rr(s,i,41)*112),y=oy+8+flr(rr(s,i,43)*112),can_pick=1})
   if(rr(s,i,31)>0.25)fc+=1
  end
 end
 if(rr(s,1,45)>0.7)add(r.objects,{kind="ingr",name="chest",x=ox+16+flr(rr(s,1,47)*96),y=oy+16+flr(rr(s,1,49)*96),can_pick=0})
 if(rr(s,1,51)>0.75)add(r.objects,{kind="ingr",name="rare_find",x=ox+16+flr(rr(s,1,53)*96),y=oy+16+flr(rr(s,1,55)*96),can_pick=0})
 r.fish_n=fc
 r.is_clean=true
end

function load_room_state(rx,ry)
 local r=_get_room(rx,ry)
 _clear_room_entities()
 if not _is_valid(r) then _fill_void_room() return end
 _gen_base_tiles(r)
 _place_deco(r)
 if(not r.is_clean)_seed_room(r,rx,ry)
 _spawn_room_objects(r,rx,ry)
end