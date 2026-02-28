red_pal=split"8,8,8,8,8,14,7,14,15,7,7,8,8,14,7"

function draw_gui()
 if inv then
  if(inv.placing)draw_place_cursor()return
  draw_held_tool()
 end
end

function draw_smoke(s) circfill(s.x,s.y,s.r,s.c) end
function draw_bubble(s) circ(s.x,s.y,s.r,s.c) end

function draw_explosion(e)
 if e.p<1 then
  circfill(e.x,e.y,e.r,7)
 elseif e.p<3 then
  circfill(e.x,e.y,e.r,0)
  if e.r>4 then
   for i=1,4 do
    create_explosion(e.x+rndrange(10),e.y+rndrange(10),rndrange(.3,.6)*e.r,e.c)
   end
   for i=0,2 do create_smoke(e.x,e.y,1,e.r+1)end
  end
  delete_registered(e)
 end
 e.p+=1
end

function draw_objects()
 local sx0,sy0,sx1,sy1=xmod-8,ymod-8,xmod+136,ymod+136
 for i=0,4 do
  local dobjs=objs.to_draw[i]
  for j=2,#dobjs do
   if dobjs[j-1].y>dobjs[j].y then
    local k=j
    while k>1 and dobjs[k-1].y>dobjs[k].y do
     local s=dobjs[k] dobjs[k]=dobjs[k-1] dobjs[k-1]=s k-=1
    end
   end
  end
  if i==2 then
   for s in all(dobjs)do
    s.vx*=.87 s.vy*=.87
    if s.x>sx0 and s.x<sx1 and s.y>sy0 and s.y<sy1 then
     ovalfill(s.x-4,s.y-1,s.x+3,s.y+6,0)
    end
   end
  end
  for obj in all(dobjs)do
   if obj.x>sx0 and obj.x<sx1 and obj.y>sy0 and obj.y<sy1 then
    obj.draw(obj)
   end
  end
 end
end

function _dsb(s)
 local sprx,z=s.x,s.z or 0
 if s.shake and s.shake>0 then s.shake-=1 sprx+=sin(t/7)end
 if s.flash and s.flash>0 then s.flash-=1 pal(red_pal)end
 draw_anim(sprx,s.y-1+z,s.name,s.state or"only",s.animt,s.faceleft)
end
function draw_self(s)
 if(s.outline)draw_outline(_dsb,s.c or 0,s)
 _dsb(s) pal()
end

anim_info={}
for d in all(split2d(
"pl,idle,.05,32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39|pl,run,.05,48,49,50,51|fish,wander,.05,80,81,82,83,84|fish,chase,.05,80,81,82,83,84|fish,eat,.05,80,81,82,83,84|kelp,small,.065,104|kelp,medium,.065,109,110,111|kelp,large,.065,105,106,107,108|coral,small,.065,85|coral,medium,.065,86,87|coral,large,.065,88,89,90"))do
if(not anim_info[d[1]])anim_info[d[1]]={dt=d[3]}
local f={} for i=4,#d do add(f,d[i])end
anim_info[d[1]][d[2]]=f
anim_info[d[1]].dt=d[3]
end

function draw_anim(x,y,char,state,t,xflip)
 local ai=anim_info[char]
 local s,dt
 if ai then s,dt=ai[state]or ai,ai.dt or 1
 else s,dt={itms[char]and itms[char].spr or 0},1 end
 local wid,hei=s.width or 1,s.height or 1
 spr(s[flr(t/dt)%#s+1],x-wid*4,y-hei*4,wid,hei,xflip or false)
end

function draw_outline(draw,c,arg)
 all_colors_to(c)
 for ox=-1,1,2 do camera(xmod+ox,ymod)draw(arg)camera(xmod,ymod+ox)draw(arg)end
 camera(xmod,ymod)all_colors_to()
end