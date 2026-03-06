function dist_sq(x1,y1,x2,y2)
   local dx,dy=x2-x1,y2-y1
   return dx*dx+dy*dy
end

function split2d(s)
   local arr=split(s,"|",false)
   for k,v in pairs(arr) do arr[k]=split(v) end
   return arr
end

function po(t,x,y,c,bg)
   ?"\#"..(c or 0)..(t),x or 2,y or 121,bg or 7
end

function update_camera()
   local ocamx,ocamy=camx,camy
   camx=lerp(0,camx,0.1)
   camy=lerp(0,camy,0.1)
   camrx-=ocamx
   camry-=ocamy
end

function cmap(o)
 if not o.cm then return false end
 local x1,y1,x2,y2=(o.x-4)\8,(o.y-4)\8,(o.x+3)\8,(o.y+3)\8
 return fc(x1,y1)or fc(x1,y2)or fc(x2,y2)or fc(x2,y1)
end
function fc(x,y)
 if(x<0 or x>=WORLD_TILES_W or y<0 or y>=WORLD_TILES_H)return false
 return fget(mget(x,y),0)
end

function rndrange(low,high)
   if(not high)high,low=low,-low
   return rnd(high-low)+low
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

