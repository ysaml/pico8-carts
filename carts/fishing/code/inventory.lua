catalog_ensure()

function _mk_slot(nm,d,n)return{name=nm,spr=d.spr,n=n,tool=d.tool,stack=d.stack}end

function init_inv()
 inv={open=false,slots={},cur=1,cols=5,placing=false,pslot=0,cd=0,swap_from=0,cslots={},eq=1,eqn="net",mobj=nil,mslots={},mrunning=false,mtimer=0,lobj=nil,lslots={}}
 inv_add"net" inv_add"fish_1" inv_add"kelp"
end

function _act_col(h)
 local def=itms[h.name]
 if (not h.flr) return
 if def and def.loot then h.use(h)create_smoke(h.x,h.y,2)
 else collect_item(h)end
end
function _act_sci(h)
 if not crop_defs[h.name] then return end
 h.use(h)create_smoke(h.x,h.y,2)
end
function _act_brk(h)create_smoke(h.x,h.y,3)end

function _flt_net(i)
 local d=itms[i.name]
 return d and not d.tool and not d.util and i.flr and not crop_defs[i.name]
end

itms={}
local _a={_act_col,_act_sci,_act_brk}
local _f={
 function(i)return crop_defs[i.name]and i.can_pick end,
 function(i)local d=itms[i.name]return d and d.block end,
 _flt_net
}
for d in all(split2d(catalog_item_rows_raw or""))do
 local k,s,fl=d[1],tonum(d[2])or 0,tonum(d[3])or 0
 local t={spr=s}
 if(band(fl,1)>0)t.stack=true
 if(band(fl,2)>0)t.tool,t.filter,t.act=true,_f[tonum(d[6])],_a[tonum(d[7])]
 if(band(fl,4)>0)t.block=true
 if(band(fl,8)>0)t.util,t.recipes,t.cat=true,{},"u"
 if(d[4]and d[4]!="")t.cat=d[4]
 if(d[8]and d[8]!="")t.loot=d[8]
 if(k=="hammer")t.filter,t.act=nil,nil
 itms[k]=t
end
for d in all(split2d(catalog_craft_rows_raw or""))do
 local o=itms[d[1]]
 if o then
  if(not o.craft)o.craft={}
  add(o.craft,{d[2],tonum(d[3])or 1})
 end
end
for d in all(split2d(catalog_util_rows_raw or""))do
 local o=itms[d[1]]
 if o then
  if(not o.recipes)o.recipes={}
  o.recipes[d[2]]={d[3],tonum(d[4])or 1}
 end
end

function inv_tool()
 local n=inv.eqn
 if(not n)return
 for i=1,15 do
  local s=inv.slots[i]
  if s and s.tool and s.name==n then inv.eq=i return s end
 end
 inv.eq=0
end

function get_uslot(i)
 if inv.lobj and i>=26 and i<=30 then return inv.lslots[i-25]end
 if inv.mobj then
  if(i==26)return inv.mslots[1]
  if(i==28)return inv.mslots[2]
 end
 return i<=15 and inv.slots[i] or i<=19 and inv.cslots[i-15] or nil
end

function set_uslot(i,v)
 if inv.lobj and i>=26 and i<=30 then inv.lslots[i-25]=v return end
 if inv.mobj then
  if i==26 then inv.mslots[1]=v return end
  if i==28 then inv.mslots[2]=v return end
 end
 if i<=15 then inv.slots[i]=v
 elseif i<=19 then inv.cslots[i-15]=v end
end

function match_craft()
 local have,best,bn={},nil,-1
 for i=1,4 do
  local s=inv.cslots[i]
  if(s)have[s.name]=(have[s.name]or 0)+1
 end
 for nm,def in pairs(itms)do
  local inp=def and def.craft
  if inp then
   local need,nt={},0
   for q in all(inp)do
    need[q[1]]=(need[q[1]]or 0)+q[2]
    nt+=q[2]
   end
   local ok=true
   for n,c in pairs(need)do
    if(have[n]or 0)<c then ok=false break end
   end
   if ok then
    for n in pairs(have)do
     if not need[n] then ok=false break end
    end
   end
   if(ok and nt>bn)best,bn={inp=inp,out={nm,1}},nt
  end
 end
 return best
end

function do_craft_from_slots()
 local r=match_craft()
 if(not r)return sfx(10)
 local need={}
 for q in all(r.inp)do need[q[1]]=(need[q[1]]or 0)+q[2]end
 for i=1,4 do
  local s=inv.cslots[i]
  if s then
   local rem=need[s.name]or 0
   if rem>0 then
    s.n-=1 need[s.name]=rem-1
    if(s.n<=0)inv.cslots[i]=nil
   end
  end
 end
 sfx(inv_add(r.out[1],r.out[2])and 3 or 10)
end

function inv_add(name,n)
 n=n or 1
 local def=itms[name]
 local mx,rem,sl=def.stack and 9 or 1,n,inv.slots
 if def.stack then
  for i=1,15 do
   if(rem<=0)break
   local s=sl[i]
   if s and s.name==name then
    local sp=mx-s.n
    if sp>0 then local a=min(sp,rem)s.n+=a rem-=a end
   end
  end
 end
 while rem>0 do
  local ok=false
  for i=1,15 do
   if(rem<=0)break
   if not sl[i] then
    local a=min(mx,rem)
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

local function _mrcp(n)
 local d=inv.mobj and itms[inv.mobj.name]
 return(d and d.recipes or{})[n]
end

local function _mach_close()
 if(not inv.mobj)return
 for i=1,2 do if(inv.mslots[i])inv_add(inv.mslots[i].name,inv.mslots[i].n)end
 inv.mobj,inv.mslots,inv.mrunning,inv.mtimer=nil,{},false,0
end

loot_data={}
function _loot_key(tx,ty)return tx..","..ty end

local function _loot_close()
 if(not inv.lobj)return
 local key=_loot_key(inv.lobj.tx,inv.lobj.ty)
 loot_data[key]={}
 for i=1,5 do loot_data[key][i]=inv.lslots[i]end
 inv.lobj,inv.lslots=nil,{}
end

function _close_inv()
 _mach_close()_loot_close()
 inv.open,inv.placing,inv.swap_from=false,false,0
 if(inv.cur>=26)inv.cur=1
end

function upd_inv()
 inv.cd=max(0,inv.cd-1)
 if inv.mrunning then
  inv.mtimer+=1
  if inv.mtimer>=60 then
   inv.mrunning,inv.mtimer=false,0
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
   if(inv.cur>20 and inv.cur<26)inv.cur=1
  end
  return
 end
 if(inv.open)return upd_inv_menu()
 if(inv.placing)return upd_inv_place()
 upd_inv_tool()
end

function upd_inv_menu()
 local ic=inv.cur
 if ic<=15 then
  local col,row=(ic-1)%5,flr((ic-1)/5)
  if(btnp'0')col=(col+4)%5
  if(btnp'1')col=(col+1)%5
  if btnp'2' then row=max(0,row-1)
  elseif btnp'3' then
   if row<2 then row+=1 else inv.cur=min(16+col,20)end
  end
  if(inv.cur<=15)inv.cur=row*5+col+1
 elseif ic>=26 then
  if inv.lobj then
   local col=ic-26
   if(btnp'0')col=(col+4)%5
   if(btnp'1')col=(col+1)%5
   if btnp'2' then inv.cur=min(16+col,20)
   else inv.cur=col+26 end
  else
   if(btnp'0'and ic>26)inv.cur=ic==28 and 26 or ic-1
   if(btnp'1'and ic<28)inv.cur=ic==26 and 28 or ic+1
   if(btnp'2')inv.cur=ic==26 and 16 or 20
  end
 else
  if(btnp'0'and ic>16)inv.cur-=1
  if(btnp'1'and ic<20)inv.cur+=1
  if(btnp'2')inv.cur=min(11+(ic-16),15)
  if btnp'3' then
   if inv.mobj then inv.cur=ic==16 and 26 or 28
   elseif inv.lobj then inv.cur=ic+10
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
   inv.swap_from=0
   if inv.mslots[2]then
    if inv_add(inv.mslots[2].name,inv.mslots[2].n)then
     inv.mslots[2]=nil sfx(3)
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
        if s.tool then inv.eqn=s.name sfx(3)
      else inv.placing,inv.pslot,inv.open=true,ic,false
      end
     end
    end
    inv.swap_from=0
   else
    local sa,sb=get_uslot(a),get_uslot(ic)
    if ic>15 and ic<20 and sa then
     if sb==nil or(sb.name==sa.name and sb.n<9)then
      if sb then sb.n+=1 set_uslot(ic,sb)
      else set_uslot(ic,_mk_slot(sa.name,sa,1))end
      sa.n-=1 set_uslot(a,sa.n>0 and sa or nil)
      sfx(3) ks=sa.n>0
     else sfx(10)end
    elseif sa and sb and sa.name==sb.name and sa.stack then
     local tot=sa.n+sb.n
     sb.n=min(tot,9)set_uslot(ic,sb)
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
    if inv_place(s.name,gx+4,gy+4)then
     s.n-=1 set_uslot(inv.pslot,s.n>0 and s or nil)
     sfx(3)
    else sfx(10)end
   else sfx(10)end
  end
  if(not get_uslot(inv.pslot))_close_inv()
 end
 if(btnp'5')_close_inv()
end

upd_inv_tool=function()
 if(not btnp'4'or btn'5')return
 local tx,ty=_faced_txty()
 local mname=_mach_map[mget(tx,ty)]
 if(mname)return open_mach(tx,ty,mname)
 local lname=_loot_map[mget(tx,ty)]
 if(lname)return open_loot(tx,ty,lname)
 local t=inv_tool()
 if(not t)return
 local def=itms[t.name]
 if t.name=="hammer" then
  if(break_wall_at_facing())sfx(7)
  return
 end
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if hit then def.act(hit)create_smoke(hit.x,hit.y,2)sfx(7)end
 elseif def and not def.tool then inv.placing,inv.pslot=true,inv.eq end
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
 local key=_loot_key(tx,ty)
 if loot_data[key]then
  for i=1,5 do
   local s=loot_data[key][i]
   if(s)spawn_o(tx*8+4,ty*8+4,s.name)
  end
  loot_data[key]=nil
 end
 mset(tx,ty,17)
 spawn_o(tx*8+4,ty*8+4,nm)
 create_smoke(tx*8+4,ty*8+4,3)
 return true
end

function find_tool_target(filter)
 local ftx=flr(pl_x/8)*8+pl.facedx*8+4
 local fty=flr(pl_y/8)*8+pl.facedy*8+4
 local best,bd=nil,400
 for ingr in all(objs.ingr)do
  local dx,dy=ingr.x-ftx,ingr.y-fty
  local d=dx*dx+dy*dy
  if d<bd and abs(dx)<=8 and abs(dy)<=8 then
   if(not filter or filter(ingr))best,bd=ingr,d
  end
 end
 return best
end

local function _open_common()
 inv.swap_from,inv.cur,inv.open=0,26,true
end

function open_mach(tx,ty,mname)
 inv.mobj={name=mname,tx=tx,ty=ty}
 inv.mslots,inv.mrunning,inv.mtimer={},false,0
 _open_common()
end

function open_loot(tx,ty,lname)
 inv.lobj={name=lname,tx=tx,ty=ty}
 local key=_loot_key(tx,ty)
 if(not loot_data[key])then
  local l={}
  local d=itms[lname]
  if d and d.loot then
   local i=1
   for nm in all(split(d.loot,","))do
    if i>5 then break end
    if(itms[nm])l[i],i=_mk_slot(nm,itms[nm],1),i+1
   end
  end
  if lname=="chest" and not l[1] then
   l[1]=_mk_slot("plastic",itms.plastic,2)
   l[2]=_mk_slot("paper",itms.paper,2)
   l[3]=_mk_slot("can",itms.can,1)
  end
  loot_data[key]=l
 end
 inv.lslots={}
 for i=1,5 do inv.lslots[i]=loot_data[key][i]end
 _open_common()
end

function item_at_grid(gx,gy)
 local gx2,gy2=flr(gx/8)*8,flr(gy/8)*8
 for ingr in all(objs.ingr)do
  if(flr(ingr.x/8)*8==gx2 and flr(ingr.y/8)*8==gy2)return true
 end
 return false
end

function collect_item(hit)
 local cd=crop_defs[hit.name]
 if inv_add(hit.name)then
  del(pl.ingr,hit)delete_registered(hit)sfx(3)
  return true
 end
 if(cd and cd.fruit and hit.can_pick)spawn_o(hit.x,hit.y,cd.fruit)
 return false
end

function inv_place(name,x,y)
 local def=itms[name]
 if def and(def.cat=="w"or def.util or def.loot)then
  local tx,ty=flr(x/8),flr(y/8)
  if(fget(mget(tx,ty),0))return false
  mset(tx,ty,def.spr)
  return true
 elseif crop_defs[name]then
  create_crop(x,y,name)
  return true
 elseif sub(name,1,5)=="fish_" then
  create_fish(x,y,name)
  return true
 else
  local o=spawn_o(x,y,name,-1)
  if(o)o.can_pick=not(def and def.block)
  return o!=nil
 end
end

function draw_held_tool()
 local tx,ty=_faced_txty()
 local sp=mget(tx,ty)
 if(_mach_map[sp]or _loot_map[sp])rect(tx*8,ty*8,tx*8+7,ty*8+7,blink_col())
 local ht=inv_tool()
 if(not ht)return
 local def=itms[ht.name]
 spr_outline(ht.spr,pl.faceleft and pl_x+2 or pl_x-9,pl_y-8+sin(t*.02)*1.5,pl.faceleft)
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if(hit)rect(hit.x-4,hit.y-4,hit.x+3,hit.y+3,blink_col())
 end
 if(ht.name=="hammer"and(_wall_map[sp]or _mach_map[sp]or _loot_map[sp]))rect(tx*8,ty*8,tx*8+7,ty*8+7,blink_col())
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

function draw_inv_menu()
 inv_tool()
 local sz,ox=10,40
 local ic,sf=inv.cur,inv.swap_from
 local mo,lo=inv.mobj,inv.lobj
 local matched=match_craft()
 rectfill(34,26,93,(mo or lo)and 86 or 73,0)
 rect(35,27,92,(mo or lo)and 85 or 72,7)
 local sl,cx,cy=inv.slots

 local function _si(ci,ix,iy)
  if(ci==sf)rect(ix-2,iy-2,ix+9,iy+9,blink_col())
  if ci==ic then rect(ix-1,iy-1,ix+8,iy+8,7)cx,cy=ix,iy end
 end

 for i=1,15 do
  local c,r=(i-1)%5,flr((i-1)/5)
  local ix,iy=ox+c*sz,30+r*sz
  if(i==inv.eq)rectfill(ix,iy,ix+7,iy+7,9)
  _si(i,ix,iy)
  _dslot(sl[i],ix,iy)
 end

 for i=1,5 do
  local ix,ci=ox+(i-1)*sz,i+15
  rect(ix,61,ix+7,68,i<5 and 5 or(matched and 11 or 8))
  _si(ci,ix,61)
  if i<5 then _dslot(inv.cslots[i],ix,61)
  elseif matched then
   local od=itms[matched.out[1]]
   if(od)spr_outline(od.spr,ix,61)
  end
 end

 if mo then
  local s1,s2=inv.mslots[1],inv.mslots[2]
  local ix_in,ix_pr,ix_out=45,56,73
  local nw=#mo.name*4
  po(mo.name,63-flr(nw/2),88)
  rect(ix_in,72,ix_in+7,79,5)
  _si(26,ix_in,72)
  _dslot(s1,ix_in,72,nil,76)
  if inv.mrunning then
   rect(ix_pr,72,ix_pr+13,79,5)
   local fill=flr(inv.mtimer/60*14)
   if(fill>0)rectfill(ix_pr,72,ix_pr+fill-1,79,10)
   local dot=flr(t/4)%3
   for d=0,2 do pset(ix_pr+4+d*3,75,d<=dot and 10 or 5)end
   if(27==ic)rect(ix_pr-1,71,ix_pr+14,80,7)cx,cy=ix_pr,72
  else
   local r=s1 and _mrcp(s1.name)
   rect(ix_pr,72,ix_pr+13,79,r and 11 or 8)
   rectfill(ix_pr+1,73,ix_pr+12,78,r and 3 or 1)
   if(27==sf)rect(ix_pr-2,70,ix_pr+15,81,blink_col())
   if(27==ic)rect(ix_pr-1,71,ix_pr+14,80,7)cx,cy=ix_pr,72
  end
  rect(ix_out,72,ix_out+7,79,9)
  _si(28,ix_out,72)
  _dslot(s2,ix_out,72,nil,76)
 end

 if lo then
  for i=1,5 do
   local ix,ci=ox+(i-1)*sz,i+25
   rect(ix,72,ix+7,79,5)
   _si(ci,ix,72)
   _dslot(inv.lslots[i],ix,72,nil,76)
  end
  local nw=#lo.name*4
  po(lo.name,63-flr(nw/2),82)
 end

 if sf>0 and cx and cy then
  local hs=get_uslot(sf)
  if(hs)_dslot(hs,cx+5,cy-5,cx+9,cy-1)
 end

 local s,ts=get_uslot(ic)
 if sf>0 and sf!=ic then ts="❎swap 🅾️back"
 elseif mo and ic==27 then ts=inv.mrunning and"processing..."or"❎run"
 elseif mo and ic==28 and inv.mslots[2]then ts="❎take"
 elseif ic==20 then ts=matched and"❎craft"or"no match"
 elseif s then
  ts=sf>0 and sf==ic and ic<=15 and(s.tool and"❎equip"or"❎place")or s.name
 end
 if(ts)po(ts)
end

function blink_col()
 return rnd(split'0,7,6,12,14,15')
end