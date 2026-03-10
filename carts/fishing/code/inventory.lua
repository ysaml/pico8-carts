catalog_ensure()

function _mk_slot(nm,d,n)return{name=nm,spr=d.spr,n=n,tool=d.tool,stack=d.stack}end

-- ── catalog ───────────────────────────────────────
itms,itms_order={},{}
local _tcol={11,9,12}

local _acts={
 function(h) -- collect / use-loot
  local d=itms[h.name]
  if(not h.flr)return
  if d and d.loot then h.use(h)create_smoke(h.x,h.y,2)
  else collect_item(h)end
 end,
 function(h) -- sickle
  if(not crop_defs[h.name])return
  h.use(h)create_smoke(h.x,h.y,2)
 end,
 function(h)create_smoke(h.x,h.y,3)end -- break
}
local _fltrs={
 function(i)return crop_defs[i.name]and i.can_pick end,
 function(i)local d=itms[i.name]return d and d.block end,
 function(i)
  local d=itms[i.name]
  return d and not d.tool and not d.util and i.flr and(not crop_defs[i.name]or i.item_drop)
 end,
}

for d in all(split2d(catalog_item_rows_raw or""))do
 local k,s,fl=d[1],tonum(d[2])or 0,tonum(d[3])or 0
 local t={spr=s,tab=d[9]or""}
 if(band(fl,1)>0)t.stack=true
 if(band(fl,2)>0)t.tool,t.filter,t.act=true,_fltrs[tonum(d[6])],_acts[tonum(d[7])]
 if(band(fl,4)>0)t.block=true
 if(band(fl,8)>0)t.util,t.recipes,t.cat=true,{},"u"
 if(d[4]and d[4]!="")t.cat=d[4]
 if(d[8]and d[8]!="")t.loot=d[8]
 if(k=="hammer")t.filter,t.act=nil,nil
 itms[k]=t add(itms_order,k)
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
-- ── slot accessors ────────────────────────────────
function get_uslot(i)
 if(i<=15)return inv.slots[i]
 if(i>=26 and i<=30 and inv.lobj)return inv.lslots[i-25]
 if(not inv.mobj)return
 return i==26 and inv.mslots[1]or(i==28 and inv.mslots[2])
end

function set_uslot(i,v)
 if(i<=15)inv.slots[i]=v return
 if(i>=26 and i<=30 and inv.lobj)then inv.lslots[i-25]=v return end
 if(not inv.mobj)return
 if(i==26)inv.mslots[1]=v
 if(i==28)inv.mslots[2]=v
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

-- ── add / remove ──────────────────────────────────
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
    if(sp>0)then local a=min(sp,rem)s.n+=a rem-=a end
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

-- ── crafting ──────────────────────────────────────
function _inv_have()
 local have={}
 for i=1,15 do
  local s=inv.slots[i]
  if(s)have[s.name]=(have[s.name]or 0)+s.n
 end
 return have
end

function _can_craft(nm,def,have)
 if(not(def and def.craft)or(def.tool and(have[nm]or 0)>0))return false
 for q in all(def.craft)do if((have[q[1]]or 0)<q[2])return false end
 return true
end

function _tab_recipes(ti)
 local out,tb={},inv.tabs[ti]
 for nm in all(itms_order)do
  local d=itms[nm]
  if(d and d.craft and d.tab==tb)add(out,nm)
 end
 return out
end

function _inv_take(nm,n)
 local rem=n
 for i=1,15 do
  if(rem<=0)break
  local s=inv.slots[i]
  if s and s.name==nm then
   local a=min(rem,s.n)s.n-=a rem-=a
   if(s.n<=0)inv.slots[i]=nil
  end
 end
 return rem<=0
end

function craft_item()
 if(inv.ccd>0)return sfx(10)
 local rs=_tab_recipes(inv.tab)
 local nm=rs[inv.csel]
 local d=nm and itms[nm]
 if(not(d and d.craft and _can_craft(nm,d,_inv_have())))return sfx(10)
 for q in all(d.craft)do _inv_take(q[1],q[2])end
 if(not inv_add(nm,1))return sfx(10)
 inv.ccd=8
 sfx(3)
 if(inv.csel>#rs and #rs>0)inv.csel=#rs
end

-- ── machine / loot ────────────────────────────────
local function _mrcp(n)
 local d=inv.mobj and itms[inv.mobj.name]
 return d and d.recipes and d.recipes[n]
end

local function _mach_close()
 if(not inv.mobj)return
 for i=1,2 do local s=inv.mslots[i]if(s)inv_add(s.name,s.n)end
 inv.mobj,inv.mslots,inv.mrunning,inv.mtimer=nil,{},false,0
end

loot_data={}
planter_tiles={}
function _loot_key(tx,ty)return tx..","..ty end

local _planter_offs={{0,-1},{1,0},{0,1},{-1,0},{1,-1},{1,1},{-1,1},{-1,-1}}

local function _planter_slot(ls)
 for i=1,5 do
  local s=ls[i]
  if(s and s.name=="kelp_seed" and s.n>0)then
   return i,s
  end
 end
end

local function _can_plant_at(tx,ty)
 if(tx<0 or tx>15 or ty<0 or ty>15)return false
 if(fc(tx,ty))return false
 return not item_at_grid(tx*8+4,ty*8+4)
end

local function _planter_try(tx,ty)
 local ls=loot_data[_loot_key(tx,ty)]
 if(not ls)return false
 local si,s=_planter_slot(ls)
 if(not si)return false
 local st=1+flr(rnd(#_planter_offs))
 for i=0,#_planter_offs-1 do
  local o=_planter_offs[((st+i-1)%#_planter_offs)+1]
  local px,py=tx+o[1],ty+o[2]
  if(_can_plant_at(px,py))then
   create_crop(px*8+4,py*8+4,"kelp_seed")
   s.n-=1
   if(s.n<=0)ls[si]=nil
   create_smoke(px*8+4,py*8+4,1.5)
   return true
  end
 end
 return false
end

function upd_auto_planters()
 if(t%30!=0)return
 for key in pairs(planter_tiles)do
  local p=split(key,",")
  local tx,ty=tonum(p[1])or-1,tonum(p[2])or-1
  if(tx<0 or tx>15 or ty<0 or ty>15 or _mach_map[mget(tx,ty)]!="planter")then
   planter_tiles[key]=nil
  else
   _planter_try(tx,ty)
  end
 end
end

local function _loot_close()
 if(not inv.lobj)return
 local key=_loot_key(inv.lobj.tx,inv.lobj.ty)
 loot_data[key]={}
 if(inv.lobj.name!="trashbin")for i=1,5 do local s=inv.lslots[i]if(s)loot_data[key][i]=s end
 inv.lobj,inv.lslots=nil,{}
end

function _close_inv()
 _mach_close()_loot_close()
 inv.open,inv.placing,inv.swap_from=false,false,0
 if(inv.cur>=26)inv.cur=1
end

function open_mach(tx,ty,mname)
 inv.mobj={name=mname,tx=tx,ty=ty}
 inv.mslots,inv.mrunning,inv.mtimer={},false,0
 inv.swap_from,inv.cur,inv.open=0,26,true
end

function open_loot(tx,ty,lname)
 inv.lobj={name=lname,tx=tx,ty=ty}
 local key=_loot_key(tx,ty)
 if not loot_data[key]then
  local l={}
  if lname=="chest"then
   l={_mk_slot("plastic",itms.plastic,1),
      _mk_slot("paper",itms.paper,1),
      _mk_slot("can",itms.can,1),
      _mk_slot("kelp_seed",itms.kelp_seed,1),
      _mk_slot("fish_1",itms.fish_1,1)
    }
  end
  loot_data[key]=l
 end
 inv.lslots={}
 for i=1,5 do inv.lslots[i]=loot_data[key][i]end
 inv.swap_from,inv.cur,inv.open=0,26,true
end

-- ── update ────────────────────────────────────────
function upd_inv()
 inv.cd=max(0,inv.cd-1)
 inv.ccd=max(0,inv.ccd-1)
 upd_auto_planters()
 if inv.mrunning then
  inv.mtimer+=1
  if inv.mtimer>=60 then
   inv.mrunning,inv.mtimer=false,0
   local ms=inv.mslots[1]
   if ms then
    local r=_mrcp(ms.name)
    if r then
     inv.mslots[2]=_mk_slot(r[1],itms[r[1]],r[2])
     ms.n-=1 if(ms.n<=0)inv.mslots[1]=nil
     sfx(3)
    end
   end
  end
 end
 if btn'4'and btn'5'and inv.cd<=0 then
  inv.cd=15
  if inv.open then _close_inv()
  else inv.open,inv.placing,inv.swap_from=true,false,0
  end
  return
 end
 if(inv.open)return upd_inv_menu()
 if(inv.placing)return upd_inv_place()
 upd_inv_tool()
end

function upd_inv_menu()
 local ic=inv.cur
 local rs=_tab_recipes(inv.tab)
 local mo,lo=inv.mobj,inv.lobj
 local lic=inv.last_inv or 11
 local lcol=(lic-1)%5
 local mslot=lcol<=1 and 26 or(lcol==2 and 27 or 28)
 local islot=mslot==26 and 11 or(mslot==27 and 13 or 15)
 if(btnp'0' or btnp'1')sfx'0'
 if(btnp'2' or btnp'3')sfx'1'
 -- ── movement ──
 if ic<=15 then
  local col,row=(ic-1)%5,flr((ic-1)/5)
  if(btnp'0')col=(col+4)%5
  if(btnp'1')col=(col+1)%5
  if(btnp'2')row=max(0,row-1) 
  if btnp'3' then
   if row<2 then row+=1
   elseif lo then inv.cur=26+col
   elseif mo then inv.cur=col<=1 and 26 or(col==2 and 27 or 28)
   else inv.cur=16 end
  end
  if(inv.cur<=15)inv.cur=row*5+col+1 inv.last_inv=inv.cur

 elseif ic==16 then
  -- craft list: L/R = prev/next tab, U = scroll up or back to inv, D = scroll down or to machine
  if btnp'0' then inv.tab=inv.tab>1 and inv.tab-1 or #inv.tabs;inv.csel=1 end
  if btnp'1' then inv.tab=inv.tab<#inv.tabs and inv.tab+1 or 1;inv.csel=1 end
  if btnp'2' then
   if inv.csel>1 then inv.csel-=1
   else inv.cur=inv.last_inv or 11 end
  end
  if btnp'3' then
   if inv.csel<#rs then inv.csel+=1
   elseif lo then inv.cur=26+lcol
   elseif mo then inv.cur=mslot end
  end
 elseif ic>=26 then
  if lo then
   local col=ic-26
   if(btnp'0')col=(col+4)%5
   if(btnp'1')col=(col+1)%5
    if(btnp'2')then
     inv.cur=11+col
     inv.last_inv=inv.cur
    else
     inv.cur=col+26
    end  -- back to inv row 3
  else -- machine: slots 26=in 27=run 28=out
   if(btnp'0'and ic>26)inv.cur=ic-1
   if(btnp'1'and ic<28)inv.cur=ic+1
   if(btnp'2')inv.cur=islot inv.last_inv=inv.cur
  end
 end

 ic=inv.cur

 -- ── actions ──
 if btnp'4' then
  if ic==16 then
   craft_item()
  elseif ic==27 and mo then
   if inv.swap_from>0 then inv.swap_from=0
   elseif not inv.mrunning and not inv.mslots[2] then
    local ms=inv.mslots[1]
    if ms and _mrcp(ms.name)then inv.mrunning,inv.mtimer=true,0
    else sfx(10)end
   else sfx(10)end
  elseif ic==28 and mo and inv.mslots[2] then
   inv.swap_from=0
   if inv_add(inv.mslots[2].name,inv.mslots[2].n)then
    inv.mslots[2]=nil sfx(3)
   else sfx(10)end
  elseif inv.swap_from>0 then
   local a=inv.swap_from
   if a==ic then
    if ic<=15 then
     local s=inv.slots[ic]
     if s then
      if s.tool then inv.eqn=s.name sfx(3)
      else inv.placing,inv.pslot,inv.open=true,ic,false end
     end
    end
    inv.swap_from=0
   else
    local sa,sb=get_uslot(a),get_uslot(ic)
    if sa and sb and sa.name==sb.name and sa.stack then
     local tot=sa.n+sb.n
     sb.n=min(tot,9)set_uslot(ic,sb)
     local ov=tot-sb.n
     if(ov>0)then sa.n=ov set_uslot(a,sa)else set_uslot(a,nil)end
     sfx(3)
    else
     set_uslot(a,sb)set_uslot(ic,sa)sfx(3)
    end
    inv.swap_from=0
   end
  else
   local us=get_uslot(ic)
   if us and(ic<=15 or ic==26 or ic==28 or(lo and ic>=26 and ic<=30))then
    inv.swap_from=ic
   end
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
     s.n-=1 set_uslot(inv.pslot,s.n>0 and s or nil)sfx(3)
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
 local key=_loot_key(tx,ty)
 if(planter_tiles[key])return open_loot(tx,ty,"planter")
 local sp=mget(tx,ty)
 local n=_mach_map[sp]
 if(n)return open_mach(tx,ty,n)
 n=_loot_map[sp]
 if(n)return open_loot(tx,ty,n)
 local ts=inv_tool()
 if(not ts)return
 if(ts.name=="bubble_wand")then
  if(bubble_wand_burst()>0)sfx(7)
  return
 end
 if(ts.name=="hammer")then
  if(break_wall_at_facing())sfx(7)
  return
 end
 local def=itms[ts.name]
 if(def and def.filter)then
  local hit=find_tool_target(def.filter)
  if(hit)def.act(hit)create_smoke(hit.x,hit.y,2)sfx(7)
 elseif(def and not def.tool)then
  inv.placing,inv.pslot=true,inv.eq
 end
end

-- ── draw ─────────────────────────────────────────
-- tab accent colors: farming=green(11), tools=orange(9), machines=blue(12)
-- layout: panel 14-113 x, top y=10; grid origin 19,14; slot step 11px
--         tabs y=51 h=10; craft list top=64; row h=16; visible rows=3

-- draw one 10×10 inventory square (slot bg + border)
local function _sq(ix,iy,bc)
--  rectfill(ix,iy,ix+9,iy+9,1)
 rect(ix,iy,ix+9,iy+9,bc or 5)      
end

-- draw item content inside a slot (sprite + count)
function _dslot(s,x,y,nx,ny)
 if s then
  spr_outline(s.spr,x,y)
  if(s.n>1)po(s.n,x+(nx or 4),y+(ny or 4))
 end
end

function _fish_stats()
 local n,hs,gs=0,0,0
 if(not objs or not objs.en)return 0,0,0
 for f in all(objs.en)do
   local h,g=f.happy or 0,f.hunger or 0
   n+=1 hs+=h gs+=g
 end
 if(n>0)hs,gs=hs/n,gs/n
 return n,flr(hs+.5),flr(gs+.5)
end

function draw_inv_menu()
 inv_tool()
 local ic,sf,mo,lo=inv.cur,inv.swap_from,inv.mobj,inv.lobj
 local rs,have,acc=_tab_recipes(inv.tab),_inv_have(),_tcol[inv.tab]
 local cx,cy
 rectfill(14,9,113,(mo or lo)and 76 or 119,0)

 for i=1,15 do
  local c,r=(i-1)%5,flr((i-1)/5)
  local ix,iy=19+c*11,14+r*11
  _sq(ix,iy,i==sf and blink_col()or(i==inv.eq and 9 or 5))
  if(i==ic)rect(ix-1,iy-1,ix+10,iy+10,7)cx,cy=ix,iy
  _dslot(inv.slots[i],ix+1,iy+1,5,5)
 end

 -- ── fish stats (right of inventory grid) ──
 local n,ha,hu=_fish_stats()
 local sx,sy=75,14
 print("fish #"..n,sx,sy,12)
 print("happy",sx,sy+8,6)
 rectfill(sx,sy+16,sx+flr(ha*.34),sy+17,11)
 print("hunger",sx,sy+21,6)
 rectfill(sx,sy+29,sx+flr(hu*.34),sy+30,10)

 -- ── tabs (only when no machine/loot open) ──
 if not mo and not lo then
  local tw=13
  for i=1,3 do
   local tx=18+(i-1)*13
   local on=i==inv.tab
   local c=on and _tcol[i]or 5
   rect(tx+1,52,tx+11,60,1)
   if(on and ic==16)line(tx+1,60,tx+11,60,c)
   print(inv.ticons[i],tx+3,on and ic==16 and 53 or 54,c)
  end

  if(#rs==0)print("no recipes",19,68,5)
  local cl0,rh,vis=64,17,3
  local sc=max(0,inv.csel-vis)
  for i=1,vis do
   local ri=i+sc
   local nm=rs[ri]
   if(not nm)break
local d,can,sel,ry=itms[nm],d and _can_craft(nm,d,have),ri==inv.csel and ic==16,cl0+(i-1)*rh
   local rc=sel and(can and 7 or 0)or(can and 6 or 1)
   if(sel)rectfill(18,ry,109,ry+rh,1)
   if(d)spr(d.spr,20,ry+1)
   print(nm..(can and" *"or""),30,ry+2,rc)
   if(d and d.craft)then
    local x=32
    for q in all(d.craft)do
     local qi=itms[q[1]]
     if(qi)spr(qi.spr,x,ry+9)print(q[2],x+9,ry+11,rc)x+=15
    end
   end
  end
  if(#rs>vis)then
   local sh=vis*rh
   local sp=flr((inv.csel-1)/max(1,#rs-1)*(sh-4))
   line(109,cl0,109,cl0+sh-1,1)
   rectfill(108,cl0+sp,110,cl0+sp+3,7)
  end
 elseif mo then
  local my,mid=53,63
  print(mo.name,mid-flr(#mo.name*2),66,5)
  local s1,s2=inv.mslots[1],inv.mslots[2]
  local ix_i,ix_p,ix_o=39,57,77
  _sq(ix_i,my,sf==26 and blink_col()or 5)
  if(ic==26)rect(ix_i-1,my-1,ix_i+10,my+10,7)cx,cy=ix_i,my
  _dslot(s1,ix_i+1,my+1,5,5)
  if(inv.mrunning)then
   local fill=flr(inv.mtimer/60*11)
   rect(ix_p,my,ix_p+12,my+9,5)
   if(fill>0)rectfill(ix_p+1,my+1,ix_p+fill,my+8,acc)
  else
   local r=s1 and _mrcp(s1.name)
   rectfill(ix_p,my,ix_p+12,my+9,r and 1 or 0)
   rect(ix_p,my,ix_p+12,my+9,r and acc or 8)
   print(r and"\x86"or"-",ix_p+4,my+2,r and acc or 5)
   if(ic==27)rect(ix_p-1,my-1,ix_p+13,my+10,7)cx,cy=ix_p,my
  end
  _sq(ix_o,my,sf==28 and blink_col()or 9)
  if(ic==28)rect(ix_o-1,my-1,ix_o+10,my+10,7)cx,cy=ix_o,my
  _dslot(s2,ix_o+1,my+1,5,5)
 elseif lo then
  local my=52
  print(lo.name,63-flr(#lo.name*2),65,5)
  for i=1,5 do
   local ix,ci=36+(i-1)*11,i+25
   _sq(ix,my,sf==ci and blink_col()or 5)
   if(ci==ic)rect(ix-1,my-1,ix+10,my+10,7)cx,cy=ix,my
   _dslot(inv.lslots[i],ix+1,my+1,5,5)
  end
 end

 if(sf>0 and cx and cy)then
  local hs=get_uslot(sf)
  if(hs)_dslot(hs,cx+6,cy-6,4,4)
 end

 local snm,us=rs[inv.csel],get_uslot(inv.cur)
 if(us and inv.cur!=16)po(us.name)
 if(inv.cur==16 and snm)po(_can_craft(snm,itms[snm],have)and"🅾️ craft "..snm or"missing materials")
 if(mo and inv.cur==27)po(inv.mrunning and"processing..."or"🅾️ run")
 if(mo and inv.cur==28 and inv.mslots[2])po"🅾️ take"
end

function blink_col()
 return rnd(split'0,7,6,12,14,15')
end

-- ── world helpers ─────────────────────────────────
function _faced_txty()
 local gx,gy=flr(pl_x/8)*8+pl.facedx*8,flr(pl_y/8)*8+pl.facedy*8
 return flr((gx+4)/8),flr((gy+4)/8)
end

function break_wall_at_facing()
 local tx,ty=_faced_txty()
 local sp=mget(tx,ty)
 local key=_loot_key(tx,ty)
 local nm=(planter_tiles[key]and"planter")or _wall_map[sp]or _mach_map[sp]or _loot_map[sp]
 if(not nm)return false
 if loot_data[key]then
  for i=1,5 do
   local s=loot_data[key][i]
   if(s)spawn_o(tx*8+4,ty*8+4,s.name)
  end
  loot_data[key]=nil
 end
 planter_tiles[key]=nil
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

function _bubble_hit(i)
 local d=itms[i.name]
 if(crop_defs[i.name])return i.can_pick
 return d and not d.tool and not d.util and i.flr and i.item_drop
end

function bubble_wand_burst()
 local ftx=flr(pl_x/8)*8+pl.facedx*8+4
 local fty=flr(pl_y/8)*8+pl.facedy*8+4
 local hits,n={},0
 for ingr in all(objs.ingr)do
  local dx,dy=ingr.x-ftx,ingr.y-fty
  if(abs(dx)<=8 and abs(dy)<=8 and _bubble_hit(ingr))add(hits,ingr)
 end
 for h in all(hits)do
  local ok=false
  if(crop_defs[h.name]and h.can_pick)h.use(h)ok=true
  if(not ok)ok=collect_item(h)
  if(ok)n+=1 create_smoke(h.x,h.y,2)
 end
 return n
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
  if(name=="chest")loot_data[_loot_key(tx,ty)]={}
  if(name=="planter")then
   local key=_loot_key(tx,ty)
   loot_data[key]=loot_data[key]or{}
   planter_tiles[key]=true
  end
  return true
 elseif crop_defs[name]then
  create_crop(x,y,name)return true
 elseif sub(name,1,5)=="fish_"then
  create_fish(x,y,name)return true
 else
  local o=spawn_o(x,y,name,-1)
  if(o)o.can_pick=not(def and def.block)
  return o!=nil
 end
end

function draw_held_tool()
 local tx,ty=_faced_txty()
 local sp=mget(tx,ty)
 local key=_loot_key(tx,ty)
 local m,w=(planter_tiles[key]and"planter")or _mach_map[sp]or _loot_map[sp],_wall_map[sp]
 if(m)rect(tx*8,ty*8,tx*8+7,ty*8+7,blink_col())
 local ht=inv_tool()
 if(not ht)return
 local def=itms[ht.name]
 spr_outline(ht.spr,pl.faceleft and pl_x+2 or pl_x-9,pl_y-8+sin(t*.02)*1.5,pl.faceleft)
 if(ht.name=="bubble_wand")then
  local ftx=flr(pl_x/8)*8+pl.facedx*8+4
  local fty=flr(pl_y/8)*8+pl.facedy*8+4
  for ingr in all(objs.ingr)do
   local dx,dy=ingr.x-ftx,ingr.y-fty
   if(abs(dx)<=8 and abs(dy)<=8 and _bubble_hit(ingr))rect(ingr.x-4,ingr.y-4,ingr.x+3,ingr.y+3,blink_col())
  end
  return
 end
 if def and def.filter then
  local hit=find_tool_target(def.filter)
  if(hit)rect(hit.x-4,hit.y-4,hit.x+3,hit.y+3,blink_col())
 end
 if(ht.name=="hammer"and(w or m))rect(tx*8,ty*8,tx*8+7,ty*8+7,blink_col())
end

function draw_place_cursor()
 local tx,ty=_faced_txty()
 local gx,gy=tx*8,ty*8
 rect(gx,gy,gx+7,gy+7,blink_col())
 local s=get_uslot(inv.pslot)
 if(s)spr_outline(s.spr,gx,gy-2)po(s.n,gx+4,gy+4)
end