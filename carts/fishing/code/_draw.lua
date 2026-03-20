red_pal=split"8,8,8,8,8,14,7,14,15,7,7,8,8,14,7"

function draw_objects()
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
   for s in all(dobjs)do ovalfill(s.x-4,s.y-3,s.x+3,s.y+3,0)end
  end
  for obj in all(dobjs)do obj.draw(obj)end
 end
end

function draw_self(s)
 local sprx,z=s.x,s.z or 0
 if(s.shake and s.shake>0)s.shake-=1 sprx+=sin(td/7)
 if(s.is_fish) po(s.happy>50 and not s.feeding and "♥" or "",s.x,s.y-12,14)
 draw_anim(sprx,s.y-4+z,s.name,s.state or"only",s.animt,s.faceleft)
end

function draw_anim(x,y,char,state,t,xflip)
 local ai=anim_info[char]
 local s,dt
 if ai then
  s,dt=ai[state],ai.dt or 1
    if(not s and state=="only" and itms[char])s={itms[char].spr}
  if(not s)s=ai.only or ai.small or ai.medium or ai.large
  if not s then
   for k,v in pairs(ai)do
    if k!="dt" and type(v)=="table" then s=v break end
   end
  end
  if(not s)s={itms[char]and itms[char].spr or 0}
 else s,dt={itms[char]and itms[char].spr or 0},1 end
 spr_outline(s[flr(t/dt)%#s+1],x-(s.width or 1)*4,y-(s.height or 1)*4,xflip)
end

function spr_outline(s,x,y,f)
 spr(s,x,y,1,1,f)
end