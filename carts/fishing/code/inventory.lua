catalog_ensure()
_inv_names,_inv_ids=catalog_names,catalog_ids

function _mk_slot(nm,d,n)return{name=nm,spr=d.spr,n=n,tool=d.tool,stack=d.stack}end

function _rw_slots(sl,off,cnt,w)
 for i=1,cnt do
  if w then
   local s=sl[i]
   dset(off+i,s and(_inv_ids[s.name]or 0)*100+s.n or 0)
  else
   local v=flr(dget(off+i))
   if v>0 then
    local nm=_inv_names[flr(v/100)]
    if nm and itms[nm] then sl[i]=_mk_slot(nm,itms[nm],v%100)end
   else sl[i]=nil end
  end
 end
end

function save_inv()
 _rw_slots(inv.slots,15,15,true)
 _rw_slots(inv.cslots,30,4,true)
 _rw_slots(inv.hb,34,5,true)
end

function load_inv()
 _rw_slots(inv.slots,15,15)
 _rw_slots(inv.cslots,30,4)
 _rw_slots(inv.hb,34,5)
end

function init_inv()
 inv={open=false,slots={},cur=1,cols=5,placing=false,pslot=0,cd=0,swap_from=0,cslots={},hb={},hc=1,mobj=nil,mslots={},mrunning=false,mtimer=0}
 inv_add("kelp",9) inv_add("stone",9) inv_add("plastic",5) inv_add"scissors" inv_add"net" inv_add"hammer" inv_add"grinder" inv_add"kiln"
end

function _act_col(h)
 local def=itms[h.name]
 if def and def.loot then
  h.use(h) create_smoke(h.x,h.y,2)
 else collect_item(h) end
end

function _act_sci(h)
 local cd=crop_defs[h.name]
 if(not cd)return
 local fruit=cd.fruit
 h.use(h)
 if(fruit)spawn_ingr(h.x,h.y,fruit)
 create_smoke(h.x,h.y,2)
end

function _act_brk(h)
 create_smoke(h.x,h.y,3)
end

function _flt_blk(tgt)
 return function(i)local d=itms[i.name]return d and d.block and d.tgt==tgt end
end

function _flt_fruit(i)
 local d=itms[i.name]
 return d and d.pickup and d.cat=="f"
end

function _flt_net(i)
 local d=itms[i.name]
 return d and d.pickup and not crop_defs[i.name]
end
_util_recipes={grinder={stone={"pebble",3},shell={"pebble",2}},kiln={kelp_leaf={"paper",1}}}
local _flt_util=function(i)return _util_recipes[i.name]!=nil end
-- T=tool:      name,spr,T,filt,act,[ing,n,...]
-- B=block:     name,spr,B,tgt,s/-,c/d/l,arg1,[arg2]
-- P=pickup:    name,spr,P,cat
-- C=craftable: name,spr,C,cat,ing,n
itms={}
local _a={_act_col,_act_sci,_act_brk}
local _f={function(i)return crop_defs[i.name]and i.can_pick end,_flt_blk"rock",_flt_net}
for d in all(catalog_defs)do
 local k,s,tp=d[1],d[2],d[3]
 local t={spr=s}
 if tp=="T" then
  local c={}
  for i=6,#d-1,2 do add(c,{d[i],d[i+1]})end
  t.tool,t.filter,t.act,t.craft=true,_f[d[4]],_a[d[5]],c
 elseif tp=="B" then
  local v,w=d[7],d[8]
  t.block,t.tgt=true,d[4]
  if(d[5]=="s")t.stack=true
  if d[6]=="c" then t.craft={{v,w}}
  elseif d[6]=="d" then t.drops={{v,w}}
  elseif d[6]=="l" then t.loot=v end
 elseif tp=="P" then
  t.stack,t.cat,t.pickup=true,d[4],true
 elseif tp=="C" then
  t.stack,t.cat,t.pickup,t.craft=true,d[4],true,{{d[5],d[6]}}
 end
 itms[k]=t
end

food,trash,crafts={},{},{}
for nm,def in pairs(itms)do
 if def.cat=="f" then add(food,nm)
 elseif def.cat=="t" then add(trash,nm)end
 if(def.craft)add(crafts,{inp=def.craft,out={nm,1}})
end

-- inv_tool now returns the active hotbar slot
function inv_tool()return inv.hb[inv.hc]end

-- slot index map: 1-15=inv, 16-19=craft, 20=craft btn, 21-25=hotbar
function get_uslot(i)
 if inv.mobj then
  if i==16 then return inv.mslots[1]end
  if i==18 then return inv.mslots[2]end
 end
 return i<=15 and inv.slots[i] or i<=19 and inv.cslots[i-15] or inv.hb[i-20]
end

function set_uslot(i,v)
 if inv.mobj then
  if i==16 then inv.mslots[1]=v return end
  if i==18 then inv.mslots[2]=v return end
 end
 if i<=15 then inv.slots[i]=v
 elseif i<=19 then inv.cslots[i-15]=v
 else inv.hb[i-20]=v end
end

function match_craft()
 local have,best,best_n={},nil,-1
 for i=1,4 do
  local s=inv.cslots[i]
  if s then have[s.name]=(have[s.name]or 0)+1 end
 end
 for r in all(crafts)do
  local need,nt={},0
  for q in all(r.inp)do
   need[q[1]]=(need[q[1]]or 0)+q[2]
   nt+=q[2]
  end
  local ok=true
  for nm,cnt in pairs(need)do
   if(have[nm]or 0)<cnt then ok=false break end
  end
  if ok then
   for nm,_ in pairs(have)do
    if not need[nm] then ok=false break end
   end
  end
  if ok and nt>best_n then
   best,best_n=r,nt
  end
 end
 return best
end

function do_craft_from_slots()
 local r=match_craft()
 if not r then sfx(10)return end
 local need={}
 for q in all(r.inp)do
  need[q[1]]=(need[q[1]]or 0)+q[2]
 end
 for i=1,4 do
  local s=inv.cslots[i]
  if s then
   local rem=need[s.name]or 0
   if rem>0 then
    s.n-=1
    need[s.name]=rem-1
    if(s.n<=0)inv.cslots[i]=nil
   end
  end
 end
 if inv_add(r.out[1],r.out[2])then sfx(6)else sfx(10)end
end

function inv_add(name,n)
 n=n or 1
 local def=itms[name]
 local rem,sl=n,inv.slots
 if def.stack then
  for i=1,15 do
   if(rem<=0)break
   if i!=8 then
    local s=sl[i]
    if s and s.name==name then
     local sp=9-s.n
     if sp>0 then local a=min(sp,rem)s.n+=a rem-=a end
    end
   end
  end
 end
 while rem>0 do
  local ok=false
  for i=1,15 do
   if(rem<=0)break
   if i!=8 and not sl[i] then
    local a=min(def.stack and 9 or 1,rem)
    sl[i]=_mk_slot(name,def,a)
    rem-=a ok=true
   end
  end
  if(not ok)return false
 end
 return true
end

function inv_rem(i,n)
 local s=inv.slots[i]
 if(not s)return
 s.n-=(n or 1)
 if(s.n<=0)inv.slots[i]=nil
end

local upd_inv_tool

function upd_inv()
 inv.cd=max(0,inv.cd-1)
 -- machine timer tick
 if inv.mrunning then
  inv.mtimer+=1
  if inv.mtimer>=30 then
   inv.mrunning=false
   inv.mtimer=30
   local ms=inv.mslots[1]
   if ms then
    local r=(_util_recipes[inv.mobj.name]or{})[ms.name]
    if r then
     inv.mslots[2]=_mk_slot(r[1],itms[r[1]],r[2])
     ms.n-=1
     if(ms.n<=0)inv.mslots[1]=nil
     sfx(6)
    end
   end
  end
 end
 if btn'4'and btn'5'and inv.cd<=0 then
  local was_open=inv.open
  inv.placing,inv.swap_from,inv.open,inv.cd=false,0,not inv.open,15
  if was_open and not inv.open and inv.mobj then
   if inv.mslots[1]then inv_add(inv.mslots[1].name,inv.mslots[1].n)end
   inv.mobj,inv.mslots,inv.mrunning,inv.mtimer=nil,{},false,0
  end
  return
 end
 if inv.open then upd_inv_menu()return end
 if inv.placing then upd_inv_place()return end
 -- cycle hotbar when idle
 if btnp'5' then inv.hc=inv.hc%5+1 return end
 upd_inv_tool()
end

function upd_inv_menu()
 local ic=inv.cur
 if ic>=21 then
  local col=ic-21
  if btnp'0' then col=(col-1+5)%5 end
  if btnp'1' then col=(col+1)%5 end
  if btnp'3' then inv.cur=col+1        -- down → grid row 0
  else inv.cur=col+21 end              -- update col only if no down nav
 elseif ic<=15 then
  local col,row=(ic-1)%inv.cols,flr((ic-1)/inv.cols)
  if btnp'0' then col=(col-1+5)%5 end
  if btnp'1' then col=(col+1)%5 end
  if btnp'2' then
   if row>0 then row-=1 else inv.cur=col+21 end  -- up from row 0 → hotbar
  elseif btnp'3' then
   if row<2 then row+=1                           -- down within grid
   else inv.cur=inv.mobj and 16 or min(16+col,20) end  -- down from row 2 → machine or craft
  end
  if(inv.cur<=15)inv.cur=row*inv.cols+col+1
 else
  if inv.mobj then
   if(btnp'0'and ic>16)inv.cur-=1
   if(btnp'1'and ic<18)inv.cur+=1
   if(btnp'2')inv.cur=min(11+(ic-16)*2,15)  -- up → grid row 2 (mapped)
  else
   if(btnp'0'and ic>16)inv.cur-=1
   if(btnp'1'and ic<20)inv.cur+=1
   if(btnp'2')inv.cur=min(11+(ic-16),15)  -- up → grid row 2
  end
 end

 ic=inv.cur
 if btnp'4' then
  if ic==17 and inv.mobj then
   -- machine start/process button
   if inv.swap_from>0 then inv.swap_from=0
   elseif not inv.mrunning then
    local ms=inv.mslots[1]
    if ms and not inv.mslots[2] then
     local r=(_util_recipes[inv.mobj.name]or{})[ms.name]
     if r then inv.mrunning,inv.mtimer=true,0 else sfx(10)end
    else sfx(10)end
   end
  elseif ic==18 and inv.mobj then
   -- take output from machine
   inv.swap_from=0
   if inv.mslots[2]then
    if inv_add(inv.mslots[2].name,inv.mslots[2].n)then inv.mslots[2]=nil sfx(6)else sfx(10)end
   end
  elseif ic==20 then
   if inv.swap_from>0 then inv.swap_from=0 else do_craft_from_slots()end
  elseif inv.swap_from>0 then
   local a,ks=inv.swap_from,false
   if a==ic then
    if ic<=15 and ic!=8 then
     local s=inv.slots[ic]
     if s then inv.placing,inv.pslot,inv.open=true,ic,false end
    end
    inv.swap_from=0
   else
    local sa,sb=get_uslot(a),get_uslot(ic)
    local mx=(sa and itms[sa.name]and(itms[sa.name].stack and 9))or 9
    if ic!=20 and ic>=16 and ic<=19 and sa then
     -- craft slots: always transfer 1 at a time
     if sb==nil then
      set_uslot(ic,{name=sa.name,spr=sa.spr,n=1,tool=sa.tool,stack=sa.stack})
      if sa.n>1 then sa.n-=1 set_uslot(a,sa)else set_uslot(a,nil)end
      sfx(6) ks=sa.n and sa.n>0
     elseif sb.name==sa.name and sb.n<mx then
      sb.n+=1 set_uslot(ic,sb)
      if sa.n>1 then sa.n-=1 set_uslot(a,sa)else set_uslot(a,nil)end
      sfx(6) ks=sa.n and sa.n>0
     else sfx(10)end
    elseif sa and sb and sa.name==sb.name and sa.stack then
      local tot=sa.n+sb.n sb.n=min(tot,mx)set_uslot(ic,sb)
      local ov=tot-sb.n
      if ov>0 then sa.n=ov set_uslot(a,sa)else set_uslot(a,nil)end
      sfx(6)
    else
     set_uslot(a,sb)set_uslot(ic,sa)sfx(6)
    end
    inv.swap_from=(ks and get_uslot(a))and a or 0
   end
  else
   local s=get_uslot(ic)
   if(s)inv.swap_from=ic
  end
 end

 if btnp'5' then
  if inv.swap_from>0 then inv.swap_from=0 else inv.open=false end
 end
end

function upd_inv_place()
 local fdx,fdy=flr(pl.facedx+.5)*8,flr(pl.facedy+.5)*8
 local gx,gy=flr(pl_x/8)*8+fdx,flr(pl_y/8)*8+fdy
 if btnp'4' then
  local s=get_uslot(inv.pslot)
  if s then
   if not item_at_grid(gx+4,gy+4)then
  if inv_place(s.name,gx+4,gy+4) then
   s.n-=1
   set_uslot(inv.pslot,s.n>0 and s or nil)
   sfx(6)
  else
   sfx(10)
  end
   else sfx(10)end
  end
  local s2=get_uslot(inv.pslot)
  if(not s2)inv.placing=false
 end
 if(btnp'5')inv.placing=false
end

upd_inv_tool=function()
 if(not btnp'4'or btn'5')return
 local t=inv_tool()
 if(not t)return
 local def=itms[t.name]
 local u=find_tool_target(_flt_util)
 if u then open_mach(u) return end
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if hit then
   def.act(hit)
   create_smoke(hit.x,hit.y,2)
   sfx(7)
  elseif t.name=="hammer" and break_wall_at_facing() then
   sfx(7)
  end
 elseif def and not def.tool then
  inv.placing,inv.pslot=true,inv.hc+20
 end
end

function break_wall_at_facing()
 local fdx,fdy=flr(pl.facedx+.5)*8,flr(pl.facedy+.5)*8
 local gx,gy=flr(pl_x/8)*8+fdx,flr(pl_y/8)*8+fdy
 local tx,ty=flr((gx+4)/8),flr((gy+4)/8)
 local nm=_wall_map[mget(tx,ty)]or _brk_map[mget(tx,ty)]
 if(not nm)return false
 mset(tx,ty,0)
 spawn_ingr(tx*8+4,ty*8+4,nm)
 create_smoke(tx*8+4,ty*8+4,3)
 return true
end

function find_tool_target(filter)
 local best,bd=nil,400
 for ingr in all(get_room_objs"ingr")do
  local dx,dy=ingr.x-pl_x,ingr.y-pl_y
  local d=dx*dx+dy*dy
  if d<bd then
   local ok=true
   if(abs(pl.facedx)>.1)ok=ok and dx*pl.facedx>0
   if(abs(pl.facedy)>.1)ok=ok and dy*pl.facedy>0
   if ok and(not filter or filter(ingr))then best,bd=ingr,d end
  end
 end
 return best
end

function use_machine(h)
 local t=inv_tool()
 local r=t and(_util_recipes[h.name]or{})[t.name]
 if not r then return end
 local s=inv.hb[inv.hc]s.n-=1
 if(s.n<=0)inv.hb[inv.hc]=nil
 for _=1,r[2]do spawn_ingr(h.x,h.y,r[1])end
 sfx(6)return true
end

function open_mach(h)
 inv.mobj=h
 inv.mslots={nil,nil}
 inv.mrunning=false
 inv.mtimer=0
 inv.swap_from=0
 if(inv.cur>18)inv.cur=16
 inv.open=true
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
  del(pl.ingr,hit)
  delete_registered(hit)
  sfx(6)
  return true
 end
 if(cd and cd.fruit and hit.can_pick)spawn_ingr(hit.x,hit.y,cd.fruit)
 return false
end

function inv_place(name,x,y)
 local def=itms[name]
 if def and def.cat=="w" then
  local tx,ty=flr(x/8),flr(y/8)
  if fget(mget(tx,ty),0) then return false end
  mset(tx,ty,def.spr)
  return true
 elseif crop_defs[name]then
  create_crop(x,y,name)
  return true
 else
  local o=spawn_ingr(x,y,name)
  local d=itms[name]
  if(o)o.can_pick=not(d and d.block)
  return o!=nil
 end
end

function draw_held_tool()
 if(not inv_tool())return
 local def=itms[inv_tool().name]
 spr_outline(inv_tool().spr,pl.faceleft and pl_x+2 or pl_x-9,pl_y-8+sin(t*.02)*1.5,pl.faceleft)
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if(hit)rect(hit.x-4,hit.y-4,hit.x+3,hit.y+3,blink_col())
 end
end

function draw_place_cursor()
 local fdx,fdy=flr(pl.facedx+.5)*8,flr(pl.facedy+.5)*8
 local gx,gy=flr(pl_x/8)*8+fdx,flr(pl_y/8)*8+fdy
 rect(gx,gy,gx+7,gy+7,blink_col())
 local s=get_uslot(inv.pslot)
 if(s)spr_outline(s.spr,gx,gy)po(s.n,gx+4,gy+4)
end
-- inv window: hotbar (21-25) top, grid (1-15) middle, craft (16-20) bottom
-- layout: hotbar y=32, grid oy=43, craft y=74
function draw_inv_menu()
 local sz,ox=10,40
 local ic,sf=inv.cur,inv.swap_from
 local matched=not inv.mobj and match_craft()
 rectfill(34,26,93,87,0)
 rect(35,27,92,86,7)
 local sl,si,cx,cy=inv.slots
 -- hotbar row (y=32, top)
 for i=1,5 do
  local ix,ci=ox+(i-1)*sz,i+20
  local s=inv.hb[i]
  rect(ix,32,ix+7,39,i==inv.hc and 9 or 5)
  if(ci==sf)rect(ix-2,30,ix+9,41,blink_col())
  if ci==ic then rect(ix-1,31,ix+8,40,7)cx,cy=ix,32 end
  if(s)spr_outline(s.spr,ix,32)
 end
 -- main grid (oy=43)
 for i=1,15 do
  local c,r=(i-1)%inv.cols,flr((i-1)/inv.cols)
  local ix,iy=ox+c*sz,43+r*sz
  local s=sl[i]
  if(i==sf)rect(ix-2,iy-2,ix+9,iy+9,blink_col())
  if i==ic then
   rect(ix-1,iy-1,ix+8,iy+8,7)si=s
   cx,cy=ix,iy
  end
  if s then
   spr_outline(s.spr,ix,iy)if(s.n>1)po(s.n,ix+4,iy+4)
  end
 end
 -- craft row (y=74, bottom): machine UI or craft slots
 if inv.mobj then
  local mnm=inv.mobj.name
  print(mnm,40,70,6)
  -- 3 elements: input(ic=16,x=40), process btn(ic=17,x=52), output(ic=18,x=68)
  local mpos={{16,40},{17,52},{18,68}}
  for _,p in pairs(mpos)do
   local ci,ix=p[1],p[2]
   if ci==17 then
    -- process button or timer bar
    local showing=inv.mrunning or inv.mtimer>0
    if showing then
     rect(ix,74,ix+11,81,5)
     local fill=flr(inv.mtimer/30*12)
     if(fill>0)rectfill(ix,74,ix+fill-1,81,inv.mrunning and 10 or 11)
     if ci==ic then rect(ix-1,73,ix+12,82,7)cx,cy=ix,74 end
    else
     local ms=inv.mslots[1]
     local r=ms and(_util_recipes[mnm]or{})[ms.name]
     rect(ix,74,ix+11,81,r and 11 or 8)
     if(ci==sf)rect(ix-2,72,ix+13,83,blink_col())
     if ci==ic then rect(ix-1,73,ix+12,82,7)cx,cy=ix,74 end
     print(">",ix+4,76,r and 7 or 6)
    end
   else
    local s=ci==16 and inv.mslots[1]or inv.mslots[2]
    rect(ix,74,ix+7,81,ci==16 and 5 or 9)
    if(ci==sf)rect(ix-2,72,ix+9,83,blink_col())
    if ci==ic then rect(ix-1,73,ix+8,82,7)cx,cy=ix,74 end
    if s then spr_outline(s.spr,ix,74)if(s.n>1)po(s.n,ix+4,78)end
   end
  end
 else
  for i=1,5 do
   local ix,ci=ox+(i-1)*sz,i+15
   rect(ix,74,ix+7,81,i<5 and 5 or(matched and 11 or 8))
   if(ci==sf)rect(ix-2,72,ix+9,83,blink_col())
   if ci==ic then rect(ix-1,73,ix+8,82,7)cx,cy=ix,74 end
   if i<5 then
    local s=inv.cslots[i]
    if(s)spr_outline(s.spr,ix,74)po(s.n,ix+4,74+4)
   else
    print("=",ix+1,76,7)
    if matched then
     local od=itms[matched.out[1]]
     if(od)spr_outline(od.spr,ix,74)
    end
   end
  end
 end
 -- swap ghost
 if sf>0 and cx and cy then
  local hs=get_uslot(sf)
  if hs then
   spr_outline(hs.spr,cx+5,cy-5)
   if(hs.n and hs.n>1)po(hs.n,cx+9,cy-1)
  end
 end
 -- tooltip
 if sf>0 then
  if sf==ic then
   local s=get_uslot(ic)
   if(s and ic!=8 and ic<=15)po("❎place")
  else po("❎swap 🅾️back")end
 elseif inv.mobj and ic==17 then
  po(inv.mrunning and"processing..."or"❎process")
 elseif inv.mobj and ic==18 then
  local s=inv.mslots[2]if(s)po("❎take "..s.name)
 elseif inv.mobj and ic==16 then
  local s=inv.mslots[1]if(s)po(s.name)
 elseif ic==20 then
  po(matched and"❎craft "..matched.out[1]or "no match")
 elseif ic>=21 then
  local s=inv.hb[ic-20]if(s)po(s.name)
 elseif ic>=16 then
  local s=inv.cslots[ic-15]if(s)po(s.name)
 elseif si then
  po(si.tool and si.name.." (tool)"or si.name,35,89)
 end
end

function blink_col()
 return rnd(split'0,7,6,12,14,15')
end