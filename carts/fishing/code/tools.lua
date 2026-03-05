function dist_sq(x1,y1,x2,y2)
   local dx,dy=x2-x1,y2-y1
   return dx*dx+dy*dy
end

function split2d(s)
   local arr=split(s,"|",false)
   for k,v in pairs(arr) do arr[k]=split(v) end
   return arr
end

function update_camera()
   local ocamx,ocamy=camx,camy
   camx=lerp(roomx-64,camx,0.1)
   camy=lerp(roomy-64,camy,0.1)
   camrx-=ocamx
   camry-=ocamy
end

function cmap(o)
 if not o.cm then return false end
 local x1,y1,x2,y2=(o.x-4)\8,(o.y-4)\8,(o.x+3)\8,(o.y+3)\8
 return fc(x1,y1)or fc(x1,y2)or fc(x2,y2)or fc(x2,y1)
end
function fc(x,y)
 local tx0,ty0=rx*16,ry*16
 if(x<tx0 or x>tx0+15 or y<ty0 or y>ty0+15)return false
 return fget(mget(x,y),0)
end

function rndrange(low,high)
   if(not high)high,low=low,-low
   return rnd(high-low)+low
end

function get_room_objs(g)
   local out,x0,y0={},rx*128,ry*128
   for o in all(objs[g] or {}) do
      if(o.x and o.y and o.x>=x0 and o.x<=x0+127 and o.y>=y0 and o.y<=y0+127)add(out,o)
   end
   return out
end

function register_to_regs(o)
   for reg in all(o.regs) do add(reg,o) end
end

function delete_registered(o)
   for reg in all(o.regs) do del(reg,o) end
end

function lerp(a,b,i) return i*a+(1-i)*b end

