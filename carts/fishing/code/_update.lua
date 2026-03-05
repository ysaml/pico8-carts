local _upd = {
 transition=function()update_transition()end,
 playing=function()
  if(inv)upd_inv()
  t+=1
 end
}

function _update60()
 local uobjs=objs.to_update
 local rx0,ry0=rx*128,ry*128
 for obj in all(uobjs)do
  if obj==pl or obj.always_update then
   obj:update()
  elseif game_state=="playing" and obj.x>=rx0 and obj.x<=rx0+128 and obj.y>=ry0 and obj.y<=ry0+128 then
   obj:update()
  end
 end
 if(game_state=="playing")update_camera()
 local f=_upd[game_state]
 if(f)f()
end
