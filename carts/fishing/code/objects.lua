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
 s.z,s.vz,s.ang,s.buffer,s.name=z or -65,0.8,0,-1,ingr
 s.isfood=itms[ingr] and itms[ingr].cat=="f"
 s.update=function(s)
  if not s.flr then
    if s.z >= 0 then
      s.flr = true
      s.can_pick = true
      create_smoke(s.x, s.y, 4)
    end
    s.vx = sin(t /60 ) * rnd(1)
    s.z += s.vz
    s.x += s.vx
  elseif s.z < 8 then
    s.z = abs(sin(t / 128 + s.animt)) * 1.5
  end
end
 s.use=function(s)
  s.uses+=1
  if s.uses>=3 then 
    delete_registered(s)
  end
  s.shake=20
 end
 s.regs={objs.to_update,objs.to_draw[2], objs.ingr , objs.trsh}
 register_to_regs(s)
 return s
end
function create_fish(x,y,n)
 local f=create_obj(x,y)
 f.name,f.hunger,f.happy,f.ecd,f.rcd,f.stk,f.cm=n,0,0,0,0,0,true
 f.spd,f.turn,f.wseed=.45+rnd(.2),.12+rnd(.05),rnd(1)
 f.is_fish=true
 f.eaten=function(s)
  s.hunger=min(s.hunger+10,100)
  s.happy=min(s.happy+15,100)
  s.ecd=20
  sfx(7)
 end
 f.regs={objs.to_update,objs.to_draw[2],objs.en}
 f.update=function(f)
  f.z=abs(sin(t/128+f.animt))*2
  f.ecd=max(0,f.ecd-1)
  f.rcd=max(0,f.rcd-1)
  f.hunger=max(0,f.hunger-.1)
  f.happy=max(0,f.happy-.05)
  f.hungry=f.hunger<30

  if f.hunger>70 and f.happy>70 and f.rcd==0 and #objs.en<20 then
   create_fish(f.x+rnd(8)-4,f.y+rnd(8)-4,f.name)
   f.rcd=1000
  end

  if f.hungry then
    local best,tar=10000
    for i in all(objs.ingr) do
      if i.isfood then
        local d=dist_sq(f.x,f.y,i.x,i.y)
        if d<best then
          best,tar=d,i
          if best<22 and f.ecd==0 then f:eaten() i.use(i) end
        end
      end
   end
   f.tar=tar
  else 
    f.tar=nil 
  end

  if f.tar then
   f.tx,f.ty=f.tar.x,f.tar.y
  elseif not f.ty or rnd(1)<.01 then
    fish_pick_wander(f,28)
  end

    move_to(f,f.tx,f.ty)
    local w=sin(t/90+f.wseed)*.015
    f.vx+=w f.vy+=cos(t/90+f.wseed)*.015
    if f.vx>f.spd then f.vx=f.spd end
    if f.vx<-f.spd then f.vx=-f.spd end
    if f.vy>f.spd then f.vy=f.spd end
    if f.vy<-f.spd then f.vy=-f.spd end

  local ox,oy=f.x,f.y
  f.x+=f.vx
    if cmap(f) then f.x=ox f.vx*=-.35 f.tx=nil end
  f.y+=f.vy
    if cmap(f) then f.y=oy f.vy*=-.35 f.ty=nil end

  f.x=mid(12,f.x,116)
  f.y=mid(12,f.y,116)

  local moved=abs(f.x-ox)+abs(f.y-oy)>.01
  f.stk=moved and 0 or f.stk+1
  if f.stk>20 then
   f.tx,f.ty=8+rnd'112',8+rnd'112'
   f.stk=0
  end
  if abs(f.vx)>.05 then f.faceleft=f.vx<0 end
 end
 register_to_regs(f)
end

function move_to(f,tx,ty)
 local dx,dy=tx-f.x,ty-f.y
 local d=sqrt(dx*dx+dy*dy)
 if d<1 then return end
 local tvx,tvy=dx/d*f.spd,dy/d*f.spd
 f.vx+=(tvx-f.vx)*f.turn
 f.vy+=(tvy-f.vy)*f.turn
end

function fish_pick_wander(f,r)
 for i=1,8 do
  local tx=mid(12,f.x+rnd(r*2)-r,116)
  local ty=mid(12,f.y+rnd(r*2)-r,116)
  if not fc(tx\8,ty\8) then
   f.tx,f.ty=tx,ty
   return
  end
 end
 f.tx,f.ty=8+rnd'112',8+rnd'112'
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
 k.regs={objs.to_update,objs.to_draw[2],objs.ingr}
 register_to_regs(k)
 return k
end