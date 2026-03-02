function create_obj(x, y)
  return {
    x=x or 0, y=y or 0,
    vx=0, vy=0,
    w=4, h=4,
    z=0, c=0, 
    animt = rnd'1',
    faceleft=false,
    draw=draw_self,
    health=0,
    outline=true,
    can_pick=false,
  }
end
function create_smoke(x,y,spd,c)
  local a=rnd'1'
  spd=.25*spd+rnd(.5*spd)
  register_to_regs{
    x=x,y=y,
    vx=spd*cos(a),vy=spd*sin(a),
    c=7,r=rndrange(1,5),
    always_update=true,
    update=update_smoke,
    draw=draw_smoke,
    regs={objs.to_update,objs.to_draw[3]}
  }
end

function update_smoke(s)
  s.x+=s.vx s.y+=s.vy
  s.vy-=.025 s.vx*=.8 s.r*=.95
  s.c=s.r<2 and(s.r<1.5 and 5 or 6)or 7
  if(s.r<.8)delete_registered(s)
end

function create_explosion(x,y,r,c)
  register_to_regs{
    x=x,y=y,r=r,w=r,p=0,
    c=c or 6,
    always_update=true,
    draw=draw_explosion,
    regs={objs.to_draw[3]}
  }
end

function create_bubble(x,y)
  register_to_regs{
    x=x,y=y,vy=-2,
    c=7,r=rndrange(3,5),
    always_update=true,
    update=update_bubble,
    draw=draw_bubble,
    regs={objs.to_update,objs.to_draw[3]}
  }
end

function update_bubble(s)
  s.y+=s.vy
  s.vy*= .9 s.r*=.98
  if(s.r<1.8)s.c=13
  if(s.r<.7)delete_registered(s)
end

function spawn_ingr(x,y,ingr)
  local s=create_obj(x,y)
  s.z,s.vz,s.ang,s.buffer,s.name,s.state=-1 or -65,0.8,0,- 1,ingr,"static"
  s.isfood,s.always_update=itms[ingr] and itms[ingr].cat=="f",true
  s.update,s.use=function(s)s.z=abs(sin(t/128+s.animt))*1.5 end,function(s)delete_registered(s)end
  s.regs={objs.to_update,objs.to_draw[2],objs.ingr}
  register_to_regs(s)
  return s
end

function create_fish(x,y)
 local f=create_obj(x,y)
 f.w,f.acc,f.maxspd,f.name,f.state,f.target_x,f.target_y,f.hunger,f.eaten=
  6,1,1,"fish","wander",x,y,0,function(s)s.hunger+=10 sfx(7)end
 f.regs,f.update={objs.to_update,objs.to_draw[2],objs.en},function(f)
  local fx,fy=f.x,f.y
  f.animt+=.01
  f.hunger-=.01
  if(f.hunger<0)f.hungry=true
  if(f.hunger>50)f.hungry=false
  local tar,best=nil,10000
  if f.hungry then
   for i in all(get_room_objs"ingr") do
    if i.flr then
     local d=dist_sq(fx,fy,i.x,i.y)
     if(d<best)tar,best=i,d
    end
   end
  end
  if tar then
   move_to(f,tar.x,tar.y,1)
   if best<22 then
    if tar.isfood then
     for i=1,3 do create_smoke(fx,fy,rnd'2'+2,14)end
    else
     create_explosion(fx,fy,8,3)
    end
    f:eaten(f)
    tar.use(tar)
   end
  else
   if(not f.tx or dist_sq(fx,fy,f.tx,f.ty)<9)f.tx,f.ty=rx*128+rnd'128',ry*128+rnd'128'
   move_to(f,f.tx,f.ty)
  end
  local vx,vy=f.vx*.85,f.vy*.85
  f.vx,f.vy,f.x,f.y=vx,vy,fx+vx,fy+vy
  if(abs(vx)>.05)f.faceleft=vx<0
 end
 register_to_regs(f)
end

-- helper function to save tokens in the main loop
function move_to(f,tx,ty)
  local a = atan2(tx-f.x, ty-f.y)
  f.vx += cos(a) * f.acc
  f.vy += sin(a) * f.acc
end


crop_defs={kelp={grow=200,food=true,fruit="kelp_leaf"},coral={grow=2500,food=true,fruit="coral_polyp"}}
crop_stage_names=split"small,medium,large"
function crop_stage(t0,g)return end
function crop_state(t0,d)local s=min(1+flr((t-t0)/d.grow),3)return crop_stage_names[s],s>=3 end

function create_crop(x,y,name,t0)
  local def=crop_defs[name]
  if(not def)return
  local k=create_obj(x,y)
  k.name,k.isfood=name,def.food
  k.t0=t0 or t
  k.draw,k.update=draw_self,function(k)
    k.animt+=.01
    k.state,k.can_pick=crop_state(k.t0,crop_defs[k.name])
  end
  k.use=function(k)k.t0=t k:update()end
  k.regs={objs.to_update,objs.to_draw[2],objs.ingr}
  register_to_regs(k)
  return k
end
