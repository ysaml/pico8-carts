
function draw_playing()
 cls(0)
 xmod,ymod=camx+shkx,camy+shky
 camera(xmod,ymod)
 pal(15,0)
 map(0,0,0,0,WORLD_TILES_W,WORLD_TILES_H)
 local bx,by=flr(xmod/16)*16,flr(ymod/16)*16
 for y=0,18,2 do
  for x=0,18,1.2 do
   local wx,wy=bx+x*8,by+y*8
   p=sin((time()-wx*.01-wy*.02)*.2)
   if(p<.8)fillp(ˇ)if(p>.5)rectfill(wx,wy,wx+15,wy+15,13)
  end
 end
 fillp()
 draw_objects()
 if inv.placing then
  draw_place_cursor() po("❎:place 🅾️:cancel")
 else
  draw_held_tool()
 end
 camera()
 if(inv.open)draw_inv_menu()
 if(inv.placing)po("❎:place 🅾️:cancel")
 if(inv_tool() and not inv.open)po(inv_tool().name)
 pal()
end

local _drw={
 playing=draw_playing,transition=draw_playing
}

function _draw()
 local f=_drw[game_state]
 if(f)f()
 draw_fade()
end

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
 draw_anim(sprx,s.y-4+z,s.name,s.state or"only",s.animt,s.faceleft)
end

function draw_anim(x,y,char,state,t,xflip)
 local ai=anim_info[char]
 local s,dt
 if ai then s,dt=ai[state]or ai,ai.dt or 1
 else s,dt={itms[char]and itms[char].spr or 0},1 end
 local wid,hei=s.width or 1,s.height or 1
   spr_outline(s[flr(t/dt)%#s+1],x-wid*4,y-hei*4,xflip)
end

function spr_outline(s,x,y,f)
   spr(s,x,y,1,1,f)
end