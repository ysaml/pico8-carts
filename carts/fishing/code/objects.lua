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

function create_smoke(x,y,spd)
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
 s.c=s.r<1.5 and 5 or(s.r<2 and 6 or 7)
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
 s.z,s.vz,s.name,s.uses=z or -65,0.8,ingr,0
 s.item_drop=true
 s.isfood=itms[ingr] and itms[ingr].cat=="f"
 s.update=function(s)
  if not s.flr then
    if(s.z>=0)s.flr=true 
    s.vx=sin(t/60)*rnd(1)
    s.z+=s.vz
    s.x+=s.vx
  elseif(s.z<8)then
   s.z=abs(sin(t/128+s.animt))*1.5
  end
end
 s.use=function(s)
  s.uses+=1
  if(s.uses>=3)delete_registered(s)
  s.shake=20
 end
 s.regs={objs.to_update,objs.to_draw[2], objs.ingr}
 if (not s.isfood) s.regs[#s.regs+1]=objs.trsh
 register_to_regs(s)
 return s
end

function create_fish(x,y,n,rcd)
 local f=create_obj(x,y)
 f.name,f.hunger,f.happy,f.ecd,f.rcd,f.stk,f.cm=n,100,50,0,rcd or 1000,0,true
 f.spd,f.turn,f.wseed=.4+rnd(.2),.12+rnd(.05),rnd(1)
 f.is_fish=true
 f.feeding=false  -- track feeding state
 f.eaten=function(s)
  s.hunger,s.happy=min(100,s.hunger+20),min(100,s.happy+15)
  s.ecd=20 sfx(7)
 end
 f.regs={objs.to_update,objs.to_draw[2],objs.en}
 f.update=function(f)
  local en=#objs.en
  f.z=abs(sin(t/128+f.animt))*2
  f.ecd,f.rcd=max(0,f.ecd-1),max(0,f.rcd-.5)
  f.hunger,f.happy=max(0,f.hunger-rnd'.08'),max(0,f.happy-en*.005*#objs.trsh)
  if f.hunger>70 and f.happy>70 and f.rcd==0 and en<10 then
   f.rcd=3000
   create_fish(f.x+rnd(8)-4,f.y+rnd(8)-4,"fish_"..en+1)
   create_smoke(f.x,f.y,5)
   sfx'5'
  end
  if f.hunger==0 then
   f.happy-=.005
   if(f.happy<0)delete_registered(f)spawn_o(f.x,f.y,"fish_dead",-1)return
  end
  -- start feeding when hungry, stop only when full
  if(f.hunger<30)f.feeding=true
  if(f.hunger>=100)f.feeding=false
  if f.feeding then
   local best,tar=10000
   for i in all(objs.ingr)do
    if i.isfood then
     local d=dist_sq(f.x,f.y,i.x,i.y)
     if(d<best)best,tar=d,i
    end
   end
   if tar then
    f.tx,f.ty=tar.x,tar.y
    if(best<22 and f.ecd==0)f:eaten()tar.use(tar)
   else
    f.feeding=false  -- no food available, give up
   end
  end
  if(not(f.ty and f.tx)or rnd()<.1)fish_pick_wander(f,50)
  move_to(f,f.tx,f.ty)
  local ws=t/90+f.wseed
  f.vx+=sin(ws)*.015 f.vy+=cos(ws)*.015
  f.vx,f.vy=mid(-f.spd,f.vx,f.spd),mid(-f.spd,f.vy,f.spd)
  local ox,oy=f.x,f.y
  f.x+=f.vx
  if(cmap(f))f.x,f.vx,f.tx=ox,f.vx*-.35,nil
  f.y+=f.vy
  if(cmap(f))f.y,f.vy,f.ty=oy,f.vy*-.35,nil
  f.stk=(abs(f.x-ox)+abs(f.y-oy)>.01)and 0 or f.stk+1
  if(f.stk>20)f.tx,f.ty,f.stk=8+rnd'112',8+rnd'112',0
  if(abs(f.vx)>.05)f.faceleft=f.vx<0
 end
 register_to_regs(f)
end

function move_to(f,tx,ty)
 local dx,dy=tx-f.x,ty-f.y
 local d=sqrt(dx*dx+dy*dy)
 if(d<1)return
 f.vx+=(dx/d*f.spd-f.vx)*f.turn
 f.vy+=(dy/d*f.spd-f.vy)*f.turn
end

function fish_pick_wander(f,r)
 for i=1,8 do
  local tx,ty=mid(12,f.x+rnd(r*2)-r,116),mid(12,f.y+rnd(r*2)-r,116)
  if(not fc(tx\8,ty\8))f.tx,f.ty=tx,ty return
 end
 f.tx,f.ty=8+rnd'112',8+rnd'112'
end

function create_crop(x,y,name,t0)
 local k=create_obj(x,y)
 k.uses, k.name,k.isfood, k.t0=0,name,false,t0 or t
 k.update=function(k)
  k.animt+=.01
  local s=mid(1,1+flr((t-k.t0)/ 100),3)
  k.state,k.can_pick=crop_stage_names[s],s>2
 end
 k.use=function(k)
  k.uses+=1
  if k.uses>=3 then 
    k.t0,k.uses=t,0
    spawn_o(k.x,k.y,"kelp_leaf",-14) 
    spawn_o(k.x,k.y,"kelp_seed",-14)
    if(rnd'1'<.5)spawn_o(k.x,k.y,"kelp_leaf",-14)
    if(rnd'1'<.5)spawn_o(k.x,k.y,"kelp_seed",-14)
    delete_registered(k)
  end
  k.shake=20
 end
 k.regs={objs.to_update,objs.to_draw[2],objs.ingr}
 register_to_regs(k)
 return k
end