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

function spawn_o(x,y,ingr)
 local s=create_obj(x,y)
 s.z,s.vz,s.ang,s.buffer,s.name=-1,0.8,0,-1,ingr
 s.isfood,s.always_update=itms[ingr] and itms[ingr].cat=="f",true
 s.update=function(s)s.z=abs(sin(t/128+s.animt))*1.5 end
 s.use=delete_registered
 s.regs=_ru2i
 register_to_regs(s)
 return s
end

function create_fish(x,y,fish_name)
 local nm=(fish_name and fish_name!="") and fish_name or "fish_1"
 local f=create_obj(x,y)
 f.name,f.target_x,f.target_y,f.hunger,f.eaten=
  nm,x,y,0,function(s)s.hunger+=10 sfx(7)end
 f.is_fish=true
 f.regs,f.update={objs.to_update,objs.to_draw[2],objs.en},function(f)
  local fx,fy=f.x,f.y
  f.animt+=.01
  f.hunger-=.1
  if(f.hunger<0)f.hungry=true
  if(f.hunger>50)f.hungry=false
  local tar,best=nil,10000
  if f.hungry then
   for i in all(get_room_objs"ingr") do
    if i.isfood then
     local d=dist_sq(fx,fy,i.x,i.y)
     if(d<best)tar,best=i,d
    end
   end
  end
  if tar then
   move_to(f,tar.x,tar.y)
   if best<22 then
    -- if(tar.isfood)
    f:eaten(f)
    tar.use(tar)
   end
  else
   if(not f.tx or dist_sq(fx,fy,f.tx,f.ty)<9)f.tx,f.ty=rx*136+rnd(120),ry*136+rnd(120)
   move_to(f,f.tx,f.ty)
  end
  local vx,vy=f.vx*.9,f.vy*.9
  f.vx,f.vy,f.x,f.y=vx,vy,fx+vx,fy+vy
  if(abs(vx)>.05)f.faceleft=vx<0
 end
 register_to_regs(f)
end

function move_to(f,tx,ty)
 local a=atan2(tx-f.x,ty-f.y)
 f.vx+=cos(a)*.06
 f.vy+=sin(a)*.06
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