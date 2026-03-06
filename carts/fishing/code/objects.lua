-- shared regs (define after objs is initialized)

function create_obj(x,y)
 return{
  x=x or 0,y=y or 0,
  vx=0,vy=0,
  w=4,h=4,
  z=0,c=0,
  animt=rnd(1),
  faceleft=false,
  draw=draw_self,
  health=0,
  outline=true,
  can_pick=false,
 }
end

function create_smoke(x,y,spd,c)
 local a=rnd(1)
 spd=.25*spd+rnd(.5*spd)
 register_to_regs{
  x=x,y=y,
  vx=spd*cos(a),vy=spd*sin(a),
  c=7,r=rndrange(1,5),
  always_update=true,
  update=update_smoke,
  draw=draw_smoke,
  regs=_ru3
 }
end

function update_smoke(s)
 s.x+=s.vx s.y+=s.vy
 s.vy-=.025 s.vx*=.8 s.r*=.95
 s.c=s.r<2 and(s.r<1.5 and 5 or 6)or 7
 if(s.r<.8)delete_registered(s)
end

function draw_smoke(s) circfill(s.x,s.y,s.r,s.c) end
function draw_bubble(s) circ(s.x,s.y,s.r,s.c) end

function create_bubble(x,y)
 register_to_regs{
  x=x,y=y,vy=-2,
  c=7,r=rndrange(3,5),
  always_update=true,
  update=update_bubble,
  draw=draw_bubble,
  regs=_ru3
 }
end

function update_bubble(s)
 s.y+=s.vy
 s.vy*=.9 s.r*=.98
 if(s.r<1.8)s.c=13
 if(s.r<.7)delete_registered(s)
end

function spawn_o(x,y,ingr,z)
 local s=create_obj(x,y)
 s.z,s.vz,s.ang,s.buffer,s.name,s.uses,s.flr=z or -65,0.8,0,-1,ingr,0,false
 s.isfood=itms[ingr] and itms[ingr].cat=="f"
 s.update=function(s)
  if not s.flr then
    if s.z >= 0 then
      s.flr = true
      s.can_pick = true
      create_smoke(s.x,s.y,3)
    end
    s.vx = sin(t /60 ) 
    s.z += s.vz
    s.x += s.vx
  elseif s.z < 8 then
    s.z = abs(sin(t / 128 + s.animt)) * 1.5
  end
 end
 s.use=function(s)
  s.uses+=1
  if s.uses>=3 then 
    s.t0,s.uses=t,0
    create_smoke(s.x,s.y,2)
    delete_registered(s)
  end
  s.shake=20
 end
 s.regs=_ru2i
 register_to_regs(s)
 return s
end

function create_fish(x,y,fish_name)
 local f=create_obj(x,y)
 f.name,f.hunger,f.repro,f.die_t,f.happy=
  fish_name or"fish_1",60,0,0,60
 f.is_fish=true
 f.eat_timer=0
 f.eaten=function(s,food)
  local v=food=="kelp_wafer"and 45 or 20
  s.hunger=min(100,s.hunger+v)
  s.happy=min(100,s.happy+(food=="kelp_wafer"and 15 or 5))
  sfx(7)
 end
 f.regs={objs.to_update,objs.to_draw[2],objs.en}
 f.update=function(f)
  f.animt+=.01
  local fn=#objs.en
  -- hunger drains faster with more fish (competition)
  f.hunger=max(0,f.hunger-.02-fn*.003)
  -- happiness tracks feeding quality
  if f.hunger>60 then f.happy=min(100,f.happy+.05)
  elseif f.hunger<30 then f.happy=max(0,f.happy-.1)
  end
  -- starving → death timer
  if f.hunger<=0 then
   f.die_t+=1
   if f.die_t>180 then
    delete_registered(f)
    create_smoke(f.x,f.y,4)
    sfx(10)
    if(#objs.en==0)game_state="gameover"
    return
   end
  else f.die_t=0 end
  -- reproduce when well-fed and happy
  if f.hunger>70 and f.happy>50 then
   f.repro+=1
   if f.repro>=max(600,3600-fn*250) then
    f.repro=0
    score+=1
    create_fish(128+rnd(100)+14,128+rnd(100)+14,
     "fish_"..(1+flr(rnd(8))))
    create_smoke(f.x,f.y,3)
    sfx(3)
   end
  else f.repro=max(0,f.repro-1) end
  -- seek food when hungry
  if f.hunger<70 then
   local best=10000
   for i in all(get_room_objs"ingr")do
    if i.isfood then
     local d=dist_sq(f.x,f.y,i.x,i.y)
     if d<best then
      best,f.tar=d,i
      if best<22 and f.eat_timer==0 then f.eat_timer=60 end
     end
    end
   end
  else
   f.tar=nil
  end

  -- handle eating timer
  if f.eat_timer>0 then
   f.eat_timer-=1
   if f.eat_timer==0 and f.tar then
    f:eaten(f.tar.name)
    f.tar.use(f.tar)
   end
  end

  if f.tar then
   f.tx,f.ty=f.tar.x,f.tar.y
  elseif(not f.tx or dist_sq(f.x,f.y,f.tx,f.ty)<9)then
  f.tx,f.ty=128+rnd(120)+4,128+rnd(120)+4
  end

  -- move + physics
  move_to(f,f.tx,f.ty)
  f.vx*=.9  f.vy*=.9
  f.x+=f.vx  f.y+=f.vy
  if(abs(f.vx)>.05)f.faceleft=f.vx<0
 end
 register_to_regs(f)
end

function move_to(f,tx,ty)
 local dx,dy=tx-f.x,ty-f.y
 local d=sqrt(dx*dx+dy*dy)
 if d<1 then return end
 f.vx+=dx/d*.06
 f.vy+=dy/d*.06
end

function create_crop(x,y,name,t0)
 local def=crop_defs[name]
 if(not def)return
 local k=create_obj(x,y)
 k.uses, k.name,k.isfood, k.t0=0,name,false,t0 or t
 k.update=function(k)
  k.animt+=.01
  k.state,k.can_pick=crop_state(k.t0,crop_defs[k.name])
 end
 k.use=function(k)
  k.uses+=1
  if k.uses>=3 then 
    k.t0,k.uses=t,0
    spawn_o(k.x,k.y,crop_defs[k.name].fruit)
  end
  k.shake=20
 end
 k.regs=_ru2i
 register_to_regs(k)
 return k
end