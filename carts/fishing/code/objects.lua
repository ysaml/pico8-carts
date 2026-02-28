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

function create_bubble(x,y,spd)
  register_to_regs{
    x=x,y=y,
    vx=spd*cos(rnd'100')+1,vy=-spd,
    c=7,r=rndrange(2,4),
    always_update=true,
    update=update_bubble,
    draw=draw_bubble,
    regs={objs.to_update,objs.to_draw[3]}
  }
end

function update_bubble(s)
  s.x+=s.vx s.y+=s.vy
  s.vy*=.9 s.vx*=.5 s.r*=.98
  if(s.r<1.8)s.c=6
  if(s.r<.7)delete_registered(s)
end


function spawn_ingr(x, y, ingr, z)
  local s = create_obj(x , y)
  s.z = z or -65
  s.vz = 0.8
  s.ang = 0
  s.buffer = -1
  s.name = ingr
  s.state = "static"
  s.isfood = itms[ingr] and itms[ingr].cat=="f"
  s.flr = false
  s.always_update = true
  s.update = upd_ingr
  s.use = function(s)
    delete_registered(s)
  end
  s.regs = { objs.to_update, objs.to_draw[2], objs.ingr }
  register_to_regs(s)
  return s
end
function upd_ingr(s)
  if not s.flr then
    if s.z >= 0 then
      s.flr = true
      s.can_pick = true
      create_explosion(s.x, s.y, 4)
    end
    s.vx = sin(t/60)
    s.z += s.vz
  else
    s.z = abs(sin(t / 128 + s.animt)) * 1.5
  end
  s.x += s.vx
  s.y += s.vy
  -- check if object moved to a different room
end

function create_fish(x, y)
  local f = create_obj(x, y)
  -- compress static data into a few lines
  f.w,f.acc,f.maxspd,f.name,f.state = 6,0.2,1,"fish","wander"
  f.target_x,f.target_y,f.hunger = x,y,0
  -- use a simple 'kill' method that reuses global functions
  f.eaten = function(s) 
    s.hunger += 10
  end
  f.kill = function(s) 
    create_explosion(s.x, s.y, 12)
    delete_registered(s)
    sfx(8) 
  end
  f.update,f.regs = update_fish,{objs.to_update, objs.to_draw[2], objs.en}
  register_to_regs(f)
  return f
end

function update_fish(f)
  f.animt+=.01
  f.hunger-=.01
  if(f.hunger<0)f.hungry=true
  if(f.hunger>50)f.hungry=false

  local tar,best=nil,10000
  if f.hungry then
    for i in all(get_room_objs"ingr") do
      if i.flr then
        local d=dist_sq(f.x,f.y,i.x,i.y)
        if(d<best)tar,best=i,d
      end
    end
  end

  if tar then
    move_to(f,tar.x,tar.y,1)
    if best<22 then
      if tar.isfood then
        for i=1,3 do create_smoke(f.x,f.y,rnd(2)+2,14)end
      else
        -- take damage if it's not food
        create_explosion(f.x,f.y,8,3)
      end
      f:eaten(f)
      tar.use(tar)
    end
  else
    if(not f.tx or dist_sq(f.x,f.y,f.tx,f.ty)<9) then
      f.tx,f.ty=rx*128+rnd(128),ry*128+rnd(128)
    end
    move_to(f,f.tx,f.ty,.7)
  end

  f.vx,f.vy=f.vx*.85,f.vy*.85
  f.x,f.y=f.x+f.vx,f.y+f.vy
  if(abs(f.vx)>.05)f.faceleft=f.vx<0
end

-- helper function to save tokens in the main loop
function move_to(f,tx,ty,mult)
  local a = atan2(tx-f.x, ty-f.y)
  f.vx += cos(a) * f.acc * mult
  f.vy += sin(a) * f.acc * mult
end
function create_kelp(x,y)
  local k=create_obj(x,y)
  k.name,k.isfood,k.can_pick="kelp",true,true
  k.state,k.life,k.draw,k.update="large",0,draw_self,update_kelp
  k.use=function(s)s.state,s.can_pick="small",false end
  k.regs={objs.to_update,objs.to_draw[2],objs.ingr}
  register_to_regs(k)
  return k
end

function update_kelp(k)
  k.animt+=.01
  k.life+=1
  if k.life%2000==0 and k.state!="large" then
    if(k.state=="small")k.state="medium" else k.state,k.can_pick="large",true
  end
end