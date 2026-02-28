function dist_sq(x1,y1,x2,y2)
   local dx,dy=x2-x1,y2-y1
   return dx*dx+dy*dy
end

function split2d(s)
   local arr=split(s,"|",false)
   for k,v in pairs(arr) do arr[k]=split(v) end
   return arr
end

_tmrs={}
function _tmr_upd()
  for i=#_tmrs,1,-1 do
    _tmrs[i].t-=1
    if _tmrs[i].t<=0 then _tmrs[i].f() deli(_tmrs,i) end
  end
end
function _tmr_add(t,f) add(_tmrs,{t=t,f=f}) end
function _tmr_rst() _tmrs={} end

function po(t,x,y,c,bg)
   ?"\#"..(c or 0)..(t),x or 2,y or 121,bg or 7
end

function update_camera()
   local ocamx,ocamy=camx,camy
   camx=lerp(roomx-64,camx,0.1)
   camy=lerp(roomy-68,camy,0.1)
   camrx-=ocamx
   camry-=ocamy
   update_shake()
end

function cmap(o)
 local ct,cb=false,false
 if o.cm then
  local x1,y1,x2,y2=o.x\8,o.y\8,(o.x+7)\8,(o.y+7)\8
  local function fc(x,y) return fget(mget(x,y),0) end
  ct=fc(x1,y1)or fc(x1,y2)or fc(x2,y2)or fc(x2,y1)
 end
 if o.cw then cb=o.x<0 or o.x+8>w or o.y<0 or o.y+8>h end
 return ct or cb
end

function update_shake()
   if abs(shkx)<0.5 and abs(shky)<0.5 then
      shkx,shky=0,0
   else
      shkx*=-0.6-rnd'0.2'
      shky*=-0.6-rnd'0.2'
   end
end

function rndrange(low,high)
   if(not high)high,low=low,-low
   return rnd(high-low)+low
end

function get_room_objs(g) return objs[g] or {} end

function update_objects()
   local uobjs=objs.to_update
   local rx0,rx1=rx*128,(rx+1)*128
   local ry0,ry1=ry*128,(ry+1)*128
   for obj in all(uobjs) do
      if obj==pl or obj.always_update or not obj.x or not obj.y then
         obj:update()
      elseif game_state=="playing" and obj.x>=rx0 and obj.x<=rx1 and obj.y>=ry0 and obj.y<=ry1 then
         obj:update()
      end
   end
end

function register_to_regs(o)
   for reg in all(o.regs) do add(reg,o) end
end

function delete_registered(o)
   for reg in all(o.regs) do del(reg,o) end
end

function all_colors_to(c)
   if c then for i=0,15 do pal(i,c) end
   else pal() end
end

function lerp(a,b,i) return i*a+(1-i)*b end

function get_tile_type(wx,wy)
  local tile=mget(flr(wx/8),flr(wy/8))
  if(fget(tile,0))return "rock"
  if(fget(tile,1))return "chest"
  if(fget(tile,2))return "rare_item"
end
