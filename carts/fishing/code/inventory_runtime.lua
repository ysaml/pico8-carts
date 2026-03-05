function upd_inv()
 inv.cd=max(0,inv.cd-1)
 -- machine timer tick (runs even when inventory is closed)
 if inv.mrunning then
  inv.mtimer+=1
  if inv.mtimer>=60 then          -- 60 frames = 2 seconds
   inv.mrunning=false
   inv.mtimer=0
   local ms=inv.mslots[1]
   if ms then
    local r=_mrcp(ms.name)
    if r then
     inv.mslots[2]=_mk_slot(r[1],itms[r[1]],r[2])
     ms.n-=1
     if(ms.n<=0)inv.mslots[1]=nil
     sfx(3)
    end
   end
  end
 end
 if btn'4'and btn'5'and inv.cd<=0 then
  inv.cd=15
  if inv.open then _close_inv()
  else
   inv.open,inv.placing,inv.swap_from=true,false,0
   if inv.cur>20 and inv.cur<26 then inv.cur=1 end
  end
  return
 end
 if inv.open then upd_inv_menu()return end
 if inv.placing then upd_inv_place()return end
 upd_inv_tool()
end

function upd_inv_menu()
 local ic=inv.cur
 if ic<=15 then
  local col,row=(ic-1)%inv.cols,flr((ic-1)/inv.cols)
  if btnp'0' then col=(col+4)%5 end
  if btnp'1' then col=(col+1)%5 end
  if btnp'2' then
  row=max(0,row-1)
  elseif btnp'3' then
  if row<2 then row+=1 else inv.cur=min(16+col,20) end
  end
  if(inv.cur<=15)inv.cur=row*inv.cols+col+1
 else
  if ic>=26 then
   if inv.lobj then
    -- loot row (26-30)
    local col=ic-26
    if btnp'0' then col=(col+4)%5 end
    if btnp'1' then col=(col+1)%5 end
    if btnp'2' then
     inv.cur=min(16+col,20)
    else
     inv.cur=col+26
    end
   else
    -- machine row
    if btnp'0' and ic>26 then inv.cur=ic==28 and 26 or ic-1 end
    if btnp'1' and ic<28 then inv.cur=ic==26 and 28 or ic+1 end
      if btnp'2' then inv.cur=ic==26 and 16 or 20 end
   end
  else
   -- craft row (16-20)
   if(btnp'0'and ic>16)inv.cur-=1
   if(btnp'1'and ic<20)inv.cur+=1
   if(btnp'2')inv.cur=min(11+(ic-16),15)  -- up → grid row 2
   -- down from craft row to machine or loot
   if btnp'3' then
    if inv.mobj then
       inv.cur=ic==16 and 26 or 28
    elseif inv.lobj then
       inv.cur=ic+10
    end
   end
  end
 end

 ic=inv.cur
 if btnp'4' then
  if ic==27 and inv.mobj then
   if inv.swap_from>0 then inv.swap_from=0
   elseif not inv.mrunning and not inv.mslots[2] then
    local ms=inv.mslots[1]
    if ms and _mrcp(ms.name) then inv.mrunning,inv.mtimer=true,0
    else sfx(10)end
   else sfx(10)end
  elseif ic==28 and inv.mobj then
   -- take output from machine
   inv.swap_from=0
   if inv.mslots[2]then
    if inv_add(inv.mslots[2].name,inv.mslots[2].n)then
     inv.mslots[2]=nil
     sfx(3)
    else sfx(10)end
   end
  elseif ic==20 then
   if inv.swap_from>0 then inv.swap_from=0 else do_craft_from_slots()end
  elseif inv.swap_from>0 then
   local a,ks=inv.swap_from,false
   if a==ic then
    if ic<=15 then
     local s=inv.slots[ic]
     if s then
      if s.tool then
       inv.eq=ic
       sfx(3)
      else
       inv.placing,inv.pslot,inv.open=true,ic,false
      end
     end
    end
    inv.swap_from=0
   else
    local sa,sb=get_uslot(a),get_uslot(ic)
    local mx=(sa and itms[sa.name]and(itms[sa.name].stack and 9))or 9
    if ic>15 and ic<20 and sa then
     -- craft slots: always transfer 1 at a time
     if sb==nil or(sb.name==sa.name and sb.n<mx) then
      if sb then sb.n+=1 set_uslot(ic,sb)
      else set_uslot(ic,_mk_slot(sa.name,sa,1))end
      sa.n-=1 set_uslot(a,sa.n>0 and sa or nil)
      sfx(3) ks=sa.n>0
     else sfx(10)end
    elseif sa and sb and sa.name==sb.name and sa.stack then
      local tot=sa.n+sb.n sb.n=min(tot,mx)set_uslot(ic,sb)
      local ov=tot-sb.n
      if ov>0 then sa.n=ov set_uslot(a,sa)else set_uslot(a,nil)end
      sfx(3)
    else
     set_uslot(a,sb)set_uslot(ic,sa)sfx(3)
    end
    inv.swap_from=(ks and get_uslot(a))and a or 0
   end
  else
   local s=get_uslot(ic)
   if(s)inv.swap_from=ic
  end
 end

 if btnp'5' then
  if inv.swap_from>0 then inv.swap_from=0
  else _close_inv()end
 end
end

function upd_inv_place()
 local tx,ty=_faced_txty()
 local gx,gy=tx*8,ty*8
 if btnp'4' then
  local s=get_uslot(inv.pslot)
  if s then
   if not item_at_grid(gx+4,gy+4)then
    if inv_place(s.name,gx+4,gy+4) then
     s.n-=1
     set_uslot(inv.pslot,s.n>0 and s or nil)
     sfx(3)
    else sfx(10)end
   else sfx(10)end
  end
  if not get_uslot(inv.pslot) then _close_inv() end
 end
 if btnp'5' then
  _close_inv()
 end
end

upd_inv_tool=function()
 if(not btnp'4'or btn'5')return
 local tx,ty=_faced_txty()
 local sp=mget(tx,ty)
 local mname=_mach_map[sp]
 if(mname)open_mach(tx,ty,mname)return
 local lname=_loot_map[sp]
 if(lname)open_loot(tx,ty,lname)return
 local t=inv_tool()
 if(not t)return
 local def=itms[t.name]
 if t.name=="hammer" then
  if(break_wall_at_facing())sfx(7)
  return
 end
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if hit then
   def.act(hit)
   create_smoke(hit.x,hit.y,2)
   sfx(7)
  end
 elseif def and not def.tool then
  inv.placing,inv.pslot=true,inv.eq
 end
end

function _faced_txty()
 local fdx,fdy=flr(pl.facedx+.5)*8,flr(pl.facedy+.5)*8
 local gx,gy=flr(pl_x/8)*8+fdx,flr(pl_y/8)*8+fdy
 return flr((gx+4)/8),flr((gy+4)/8)
end

function break_wall_at_facing()
 local tx,ty=_faced_txty()
 local sp=mget(tx,ty)
 local nm=_wall_map[sp]or _mach_map[sp]or _loot_map[sp]
 if(not nm)return false
 local cx,cy=tx*8+4,ty*8+4
 local key=_loot_key(tx,ty)
 if loot_data[key] then
  for i=1,5 do
   local s=loot_data[key][i]
   if(s)spawn_o(cx,cy,s.name)
  end
  loot_data[key]=nil
 end
 mset(tx,ty,17)
 spawn_o(cx,cy,nm)
 create_smoke(cx,cy,3)
 return true
end

function find_tool_target(filter)
 local ftx=flr(pl_x/8)*8+pl.facedx*8+4
 local fty=flr(pl_y/8)*8+pl.facedy*8+4
 local best,bd=nil,400
 for ingr in all(get_room_objs"ingr")do
  local dx,dy=ingr.x-ftx,ingr.y-fty
  local d=dx*dx+dy*dy
  if d<bd and abs(dx)<=8 and abs(dy)<=8 then
   if(not filter or filter(ingr))then best,bd=ingr,d end
  end
 end
 return best
end

function open_mach(tx,ty,mname)
 inv.mobj,inv.mslots,inv.mrunning,inv.mtimer={name=mname,tx=tx,ty=ty},{nil,nil},false,0
 inv.swap_from,inv.cur,inv.open=0,26,true
end

function open_loot(tx,ty,lname)
 inv.lobj={name=lname,tx=tx,ty=ty}
 local key=_loot_key(tx,ty)
 if(not loot_data[key])loot_data[key]={}
 inv.lslots={}
 for i=1,5 do inv.lslots[i]=loot_data[key][i]end
 inv.swap_from,inv.cur,inv.open=0,26,true
end

function item_at_grid(gx,gy)
 local gx2,gy2=flr(gx/8)*8,flr(gy/8)*8
 for ingr in all(get_room_objs"ingr")do
  if(flr(ingr.x/8)*8==gx2 and flr(ingr.y/8)*8==gy2)return true
 end
 return false
end

function collect_item(hit)
 local nm=hit.name
 local cd=crop_defs[nm]
 if inv_add(nm)then
  delete_registered(hit)
  sfx(3)
  return true
 end
 if(cd and cd.fruit and hit.can_pick)spawn_o(hit.x,hit.y,cd.fruit)
 return false
end

function inv_place(name,x,y)
 local def=itms[name]
 if def and (def.cat=="w" or def.util or def.loot) then
  local tx,ty=flr(x/8),flr(y/8)
  if fget(mget(tx,ty),0) then return false end
  mset(tx,ty,def.spr)
  return true
 elseif crop_defs[name]then
  create_crop(x,y,name)
  return true
 else
  local o=spawn_o(x,y,name)
  if(o)o.can_pick=not(def and def.block)
  return o!=nil
 end
end

function draw_held_tool()
 local tx,ty=_faced_txty()
 local sp=mget(tx,ty)
 local gx,gy=tx*8,ty*8
 if(_mach_map[sp]or _loot_map[sp])rect(gx,gy,gx+7,gy+7,blink_col())
 local ht=inv_tool()
 if(not ht)return
 local def=itms[ht.name]
 spr_outline(ht.spr,pl.faceleft and pl_x+2 or pl_x-9,pl_y-8+sin(t*.02)*1.5,pl.faceleft)
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if(hit)rect(hit.x-4,hit.y-4,hit.x+3,hit.y+3,blink_col())
 end
 if ht.name=="hammer" then
  if(_wall_map[sp]or _mach_map[sp]or _loot_map[sp])rect(gx,gy,gx+7,gy+7,blink_col())
 end
end

function draw_place_cursor()
 local tx,ty=_faced_txty()
 local gx,gy=tx*8,ty*8
 rect(gx,gy,gx+7,gy+7,blink_col())
 local s=get_uslot(inv.pslot)
 if(s)spr_outline(s.spr,gx,gy-2)po(s.n,gx+4,gy+4)
end

function _dslot(s,x,y,nx,ny)
 if s then
  spr_outline(s.spr,x,y)
  if(s.n>1)po(s.n,nx or x+4,ny or y+4)
 end
end

-- inv window: grid (1-15) top, craft (16-20) bottom
-- layout: grid oy=43, craft y=74, machine y=85
-- machine slot x-positions: input=40, process=52(w=14), output=70
function draw_inv_menu()
 local sz,ox=10,40
 local ic,sf=inv.cur,inv.swap_from
 local matched=match_craft()
 local wbot=(inv.mobj or inv.lobj) and 98 or 87
 rectfill(34,26,93,wbot,0)
 rect(35,27,92,wbot-1,7)
 local sl,cx,cy=inv.slots
 -- main grid (oy=43)
 for i=1,15 do
  local c,r=(i-1)%inv.cols,flr((i-1)/inv.cols)
  local ix,iy=ox+c*sz,43+r*sz
  local s=sl[i]
  if(i==sf)rect(ix-2,iy-2,ix+9,iy+9,blink_col())
  if i==ic then
    rect(ix-1,iy-1,ix+8,iy+8,7)
   cx,cy=ix,iy
  end
  _dslot(s,ix,iy)
 end
 -- craft row (y=74)
 for i=1,5 do
  local ix,ci=ox+(i-1)*sz,i+15
  rect(ix,74,ix+7,81,i<5 and 5 or(matched and 11 or 8))
  if(ci==sf)rect(ix-2,72,ix+9,83,blink_col())
  if ci==ic then rect(ix-1,73,ix+8,82,7)cx,cy=ix,74 end
  if i<5 then
   local s=inv.cslots[i]
    _dslot(s,ix,74)
  else
   if matched then
    local od=itms[matched.out[1]]
    if(od)spr_outline(od.spr,ix,74)
   end
  end
 end

 -- machine row (y=85): input(26) -> process(27) -> output(28)
 -- centered in window (inner x=35-92, center=63)
 -- layout: [in:45,w=8] >[proc:56,w=14]> [out:73,w=8]
 if inv.mobj then
  local mnm=inv.mobj.name
  local ix_in,ix_pr,ix_out=45,56,73

  -- machine name label centered
  local nw=#mnm*4
  po(mnm,63-flr(nw/2),101)
  -- input slot (blue tint)
  local s1=inv.mslots[1]
  rect(ix_in,85,ix_in+7,92,5)
  if(26==sf)rect(ix_in-2,83,ix_in+9,94,blink_col())
  if 26==ic then rect(ix_in-1,84,ix_in+8,93,7)cx,cy=ix_in,85 end
  _dslot(s1,ix_in,85,nil,89)

  -- process button (width=14)
  local s2=inv.mslots[2]
  if inv.mrunning then
   -- progress bar while running (green)
   rect(ix_pr,85,ix_pr+13,92,5)
   local fill=flr(inv.mtimer/60*14)  -- updated for 60-frame timer
   if(fill>0)rectfill(ix_pr,85,ix_pr+fill-1,92,10)
   -- animated dots
   local dot=flr(t/4)%3
   for d=0,2 do pset(ix_pr+4+d*3,88,d<=dot and 10 or 5)end
   if 27==ic then rect(ix_pr-1,84,ix_pr+14,93,7)cx,cy=ix_pr,85 end
  else
   local r=s1 and _mrcp(s1.name)
   local btn_col=r and 11 or 8
   rect(ix_pr,85,ix_pr+13,92,btn_col)
   rectfill(ix_pr+1,86,ix_pr+12,91,r and 3 or 1)
   if(27==sf)rect(ix_pr-2,83,ix_pr+15,94,blink_col())
   if 27==ic then rect(ix_pr-1,84,ix_pr+14,93,7)cx,cy=ix_pr,85 end
  end

  -- output slot (yellow tint)
  rect(ix_out,85,ix_out+7,92,9)
  if(28==sf)rect(ix_out-2,83,ix_out+9,94,blink_col())
  if 28==ic then rect(ix_out-1,84,ix_out+8,93,7)cx,cy=ix_out,85 end
  _dslot(s2,ix_out,85,nil,89)
 end

 -- loot row (y=85): 5 storage slots (26-30)
 if inv.lobj then
  local lnm=inv.lobj.name
  for i=1,5 do
   local ix,ci=ox+(i-1)*sz,i+25
   local s=inv.lslots[i]
   rect(ix,85,ix+7,92,5)
   if(ci==sf)rect(ix-2,83,ix+9,94,blink_col())
   if ci==ic then rect(ix-1,84,ix+8,93,7)cx,cy=ix,85 end
  _dslot(s,ix,85,nil,89)
  end
  local nw=#lnm*4
  po(lnm,63-flr(nw/2),95)
 end

 -- swap ghost
 if sf>0 and cx and cy then
  local hs=get_uslot(sf)
  if hs then
     _dslot(hs,cx+5,cy-5,cx+9,cy-1)
  end
 end
 -- tooltip
 local ts
 if sf>0 and sf!=ic then ts="❎swap 🅾️back"
 elseif inv.mobj and ic==27 then ts=inv.mrunning and"processing..."or"❎run"
 elseif inv.mobj and ic==28 then ts=inv.mslots[2]and"❎take"
 elseif ic==20 then ts=matched and"❎craft"or"no match"
 else
  local s=get_uslot(ic)
  if s then
  if sf>0 and sf==ic and ic<=15 then ts=s.tool and"❎equip"or"❎place"
  else ts=s.name end
  end
 end
 if(ts)po(ts)
end

function blink_col()
 return rnd(split'0,7,6,12,14,15')
end
