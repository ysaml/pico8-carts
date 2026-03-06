red_pal=split"8,8,8,8,8,14,7,14,15,7,7,8,8,14,7"

function draw_objects()
 local sx0,sy0,sx1,sy1=xmod-8,ymod-8,xmod+129,ymod+129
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
    if s.x>sx0 and s.x<sx1 and s.y>sy0 and s.y<sy1 then
     ovalfill(s.x-4,s.y-3,s.x+3,s.y+3,0)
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

function draw_self(s)
 local sprx,z=s.x,s.z or 0
 if s.shake and s.shake>0 then s.shake-=1 sprx+=sin(t/7)end
 s.z=abs(sin(t/128+s.animt))*1.5
 draw_anim(sprx,s.y-4+z,s.name,s.state or"only",s.animt,s.faceleft)
end

function draw_anim(x,y,char,state,t,xflip)
 local ai=anim_info[char]
 local s,dt
 if ai then
   s,dt=ai[state],ai.dt or 1
   if not s then s=ai.only or ai.small or ai.medium or ai.large end
   if not s then
    for k,v in pairs(ai) do
      if k!="dt" and type(v)=="table" then s=v break end
    end
   end
   if not s then s={itms[char]and itms[char].spr or 0} end
 else s,dt={itms[char]and itms[char].spr or 0},1 end
 local wid,hei=s.width or 1,s.height or 1
   spr_outline(s[flr(t/dt)%#s+1],x-wid*4,y-hei*4,xflip)
end

function spr_outline(s,x,y,f)
   spr(s,x,y,1,1,f)
end

-- function draw_outline(draw,c,arg)
--  all_colors_to(c)
--  for ox=-1,1,2 do camera(xmod+ox,ymod)draw(arg)camera(xmod,ymod+ox)draw(arg)end
--  camera(xmod,ymod)
--  all_colors_to()
-- end