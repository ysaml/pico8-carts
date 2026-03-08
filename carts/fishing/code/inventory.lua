catalog_ensure()

function _mk_slot(nm,d,n)return{name=nm,spr=d.spr,n=n,tool=d.tool,stack=d.stack}end

-- ── catalog ───────────────────────────────────────
itms,itms_order={},{}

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
  return d and not d.tool and not d.util and i.flr and not crop_defs[i.name]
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

-- ── init ──────────────────────────────────────────
function init_inv()
 inv={
  open=false,slots={},cur=1,
  placing=false,pslot=0,cd=0,swap_from=0,
  eq=1,eqn="net",
  mobj=nil,mslots={},mrunning=false,mtimer=0,
  lobj=nil,lslots={},
  tab=1,tabs=split"farming,tools,machines",
  ticons=split"♥,★,◆",
  csel=1  -- craft list selection index
 }
 inv_add"net" inv_add"fish_1" inv_add"kelp" inv_add"stone_wall" inv_add"coral_wall" inv_add"kiln"
end

-- ── slot accessors ────────────────────────────────
function get_uslot(i)
 if inv.lobj and i>=26 and i<=30 then return inv.lslots[i-25]end
 if inv.mobj then
  if(i==26)return inv.mslots[1]
  if(i==28)return inv.mslots[2]
 end
 return i<=15 and inv.slots[i]or nil
end

function set_uslot(i,v)
 if inv.lobj and i>=26 and i<=30 then inv.lslots[i-25]=v return end
 if inv.mobj then
  if i==26 then inv.mslots[1]=v return end
  if i==28 then inv.mslots[2]=v return end
 end
 if(i<=15)inv.slots[i]=v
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

function _can_craft(def,have)
 if(not def or not def.craft)return false
 for q in all(def.craft)do
  if((have[q[1]]or 0)<q[2])return false
 end
 return true
end

function _tab_recipes(ti)
 local have,out=_inv_have(),{}
 for nm in all(itms_order)do
  local d=itms[nm]
  if d and d.craft and d.tab==inv.tabs[ti] and _can_craft(d,have)then add(out,nm)end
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
 local rs=_tab_recipes(inv.tab)
 local nm=rs[inv.csel]
 if(not nm)return sfx(10)
 local d=itms[nm]
 if(not d or not d.craft)return sfx(10)
 if(not _can_craft(d,_inv_have()))return sfx(10)
 for q in all(d.craft)do _inv_take(q[1],q[2])end
 if inv_add(nm,1)then
  sfx(3)
  local nr=#_tab_recipes(inv.tab)
  if(inv.csel>nr and nr>0)inv.csel=nr
 else sfx(10)end
end

-- ── machine / loot ────────────────────────────────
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

function open_mach(tx,ty,mname)
 inv.mobj={name=mname,tx=tx,ty=ty}
 inv.mslots,inv.mrunning,inv.mtimer={},false,0
 inv.swap_from,inv.cur,inv.open=0,26,true
end

function open_loot(tx,ty,lname)
 inv.lobj={name=lname,tx=tx,ty=ty}
 local key=_loot_key(tx,ty)
 if not loot_data[key]then
  local l,d={},itms[lname]
  if d and d.loot then
   local i=1
   for nm in all(split(d.loot,","))do
    if(i>5)break
    if(itms[nm])l[i]=_mk_slot(nm,itms[nm],1)i+=1
   end
  end
  if lname=="chest"and not l[1]then
   l={_mk_slot("plastic",itms.plastic,2),
      _mk_slot("paper",itms.paper,2),
      _mk_slot("can",itms.can,1)}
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

 -- ── movement ──
 if ic<=15 then
  local col,row=(ic-1)%5,flr((ic-1)/5)
  if(btnp'0')col=(col+4)%5
  if(btnp'1')col=(col+1)%5
  if(btnp'2')row=max(0,row-1)
  if btnp'3' then
   if row<2 then row+=1
   elseif mo then inv.cur=26
   elseif lo then inv.cur=26
   else inv.cur=16 end
  end
  if(inv.cur<=15)inv.cur=row*5+col+1

 elseif ic==16 then
  -- craft list: L/R = prev/next tab, U = scroll up or back to inv, D = scroll down or to machine
  if btnp'0' then inv.tab=inv.tab>1 and inv.tab-1 or #inv.tabs;inv.csel=1 end
  if btnp'1' then inv.tab=inv.tab<#inv.tabs and inv.tab+1 or 1;inv.csel=1 end
  if btnp'2' then
   if inv.csel>1 then inv.csel-=1
   else inv.cur=11 end
  end
  if btnp'3' then
   if inv.csel<#rs then inv.csel+=1
   elseif mo or lo then inv.cur=26 end
  end

 elseif ic>=26 then
  if lo then
   local col=ic-26
   if(btnp'0')col=(col+4)%5
   if(btnp'1')col=(col+1)%5
   if btnp'2' then inv.cur=11+col  -- back to inv row 3
   else inv.cur=col+26 end
  else -- machine: slots 26=in 27=run 28=out
   if(btnp'0'and ic>26)inv.cur=ic-1
   if(btnp'1'and ic<28)inv.cur=ic+1
   if(btnp'2')inv.cur=ic==26 and 11 or 15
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
  if(hit)then def.act(hit)create_smoke(hit.x,hit.y,2)sfx(7)end
 elseif def and not def.tool then
  inv.placing,inv.pslot=true,inv.eq
 end
end

-- ── draw ─────────────────────────────────────────
-- tab accent colors: farming=green, tools=orange, machines=blue
local _tacc={11,9,12}

-- layout constants (centralised so tweaking is easy)
local lay={
 px0=14, px1=113,  -- panel left/right  (99px wide)
 py0=10,            -- panel top
 ox=19, iy0=14,    -- grid origin x/y
 sz=11,             -- slot step (10px slot + 1px gap)
 tab_y=51, tab_h=10,
 cl0=64,            -- craft list top y
 rh=16,             -- craft row height (8 result + 1 gap + 8 ingr)
 vis=3,             -- visible craft rows
}

function _fish_stats()
 local n,hs,gs,hn,bn=0,0,0,0,0
 if(not objs or not objs.en)return 0,0,0,0,0
 for f in all(objs.en)do
  if(f.is_fish)then
   local h,g=f.happy or 0,f.hunger or 0
   n+=1 hs+=h gs+=g
   if(g<30)hn+=1
   if(g>70 and h>70)bn+=1
  end
 end
 if(n>0)hs/=n
 if(n>0)gs/=n
 return n,flr(hs+.5),flr(gs+.5),hn,bn
end

function draw_fish_top_ui()
 local n,ha,hu,hn,bn=_fish_stats()
 rectfill(0,0,127,7,1)
 line(0,7,127,7,5)
 print("fish:"..n,1,1,7)
 print("hap:"..ha,30,1,11)
 print("fed:"..hu,60,1,10)
 print("hun:"..hn,89,1,hn>0 and 8 or 3)
 print("ok:"..bn,111,1,12)
end

-- draw one 10×10 inventory square (slot bg + border)
local function _sq(ix,iy,bc)
--  rectfill(ix,iy,ix+9,iy+9,1)
 rect(ix,iy,ix+9,iy+9,bc or 5)
end

-- draw item content inside a slot (sprite + count)
function _dslot(s,x,y,nx,ny)
 if s then
  spr_outline(s.spr,x,y)
  if(s.n>1)po(s.n,nx or x+4,ny or y+4)
 end
end

function draw_inv_menu()
 inv_tool()
 local ic,sf=inv.cur,inv.swap_from
 local mo,lo=inv.mobj,inv.lobj
 local rs=_tab_recipes(inv.tab)
 local acc=_tacc[inv.tab]
 local cx,cy   -- set when cursor is drawn, used for swap ghost

 -- panel
 local py1=lay.cl0+lay.vis*lay.rh+((mo or lo)and 22 or 0)+2
 rectfill(lay.px0,lay.py0,lay.px1,py1,0)
 rect(lay.px0+1,lay.py0+1,lay.px1-1,py1-1,7)

 -- ── inventory grid ──
 local sl=inv.slots
 for i=1,15 do
  local c,r=(i-1)%5,flr((i-1)/5)
  local ix,iy=lay.ox+c*lay.sz,lay.iy0+r*lay.sz

  -- slot square: colour depends on state
  local bc=5
  if(i==inv.eq)bc=9           -- equipped: orange border
  if(i==sf)   bc=blink_col()  -- swap source: blink
  _sq(ix,iy,bc)

  -- cursor ring (1px outside the slot box)
  if i==ic then
   rect(ix-1,iy-1,ix+10,iy+10,7)
   cx,cy=ix,iy
  end

  -- item sprite + stack count inside the square
  _dslot(sl[i],ix+1,iy+1,ix+6,iy+6)
 end

 -- ── fish stats (right of inventory grid) ──
 local n,ha,hu,hn,bn=_fish_stats()
 local sx,sy=74,14
 print("fish",sx,sy,12)
 print("#"..n,sx+22,sy,7)
 print("happy",sx,sy+8,6)
 rect(sx,sy+15,sx+36,sy+18,5)
 rectfill(sx+1,sy+16,sx+1+flr(ha*.34),sy+17,11)
 print("fed",sx,sy+21,6)
 rect(sx,sy+28,sx+36,sy+31,5)
 rectfill(sx+1,sy+29,sx+1+flr(hu*.34),sy+30,10)
 print("hun:"..hn,sx,sy+35,hn>0 and 8 or 3)
 print("ok:"..bn,sx+20,sy+35,12)

 -- ── tabs ──
--  line(lay.px0+2,lay.tab_y-1,lay.px1-2,lay.tab_y-1,5)
 local tw=13
 for i=1,3 do
  local tx=lay.px0+4+(i-1)*tw
  local ty=lay.tab_y
  local on=(i==inv.tab)
  local ac=_tacc[i]
  if on then
    rectfill(tx+1,ty+1,tx+tw-2,ty+lay.tab_h-1,1)
    line(tx+1,ty+lay.tab_h-1,tx+tw-2,ty+lay.tab_h-1,ac)
   print(inv.ticons[i],tx+3,ty+2,ac)
--    print(inv.tabs[i],tx+10,ty+2,7)
  else
    rect(tx+1,ty+2,tx+tw-2,ty+lay.tab_h-1,1)
   print(inv.ticons[i],tx+3,ty+3,5)
  end
 end

 -- ── craft list (replaces machine/loot area when those are open) ──
 local cl0,rh,vis=lay.cl0,lay.rh,lay.vis

 if not mo and not lo then

  -- craft area focus frame
  if ic==16 then
     rect(lay.px0+3,cl0-1,lay.px1-3,cl0+vis*rh-1,acc)
     cx,cy=lay.px0+3,cl0
  end

  if #rs==0 then
     print("nothing craftable",lay.ox,cl0+4,5)
  else
   local scroll=max(0,inv.csel-vis)
   for i=1,vis do
    local ri=i+scroll
    local nm=rs[ri]
    if(not nm)break
    local d=itms[nm]
    local ry=cl0+(i-1)*rh
    local sel=(ri==inv.csel and ic==16)

    -- row background
    if sel then
      rectfill(lay.px0-1,ry-1,lay.px1+1,ry+rh,0)
      rectfill(lay.px0,ry,lay.px1,ry+rh-1,1)
      line(lay.px0,ry,lay.px1,ry,acc)   -- top accent bar
    else
     -- subtle separator between rows
      if(i>1)line(lay.px0+3,ry,lay.px1-3,ry,1)
    end

    -- top line: result sprite + result name
      local rx=lay.px0+4
    if d then spr(d.spr,rx,ry+1) end
    print(nm,rx+10,ry+2,sel and 7 or 6)

    -- bottom line: ingredient sprites + ×count
    local ix2=rx
    if d and d.craft then
     for _,q in ipairs(d.craft)do
      local qi=itms[q[1]]
      if qi then
       spr(qi.spr,ix2,ry+9)
       local cnt=q[2]>1 and ""..q[2] or""
       local cw=#cnt*4
       print(cnt,ix2+9,ry+11,5)
       ix2+=10+cw+2
      end
     end
    end

    -- arrow + result again (right-justified) only when selected
    if sel and d then
      local ax=lay.px1-12
     print(">",ax-4,ry+11,acc)  -- → arrow char
     spr(d.spr,ax+1,ry+9)
    end
   end

   -- scrollbar in right gutter
   if #rs>vis then
    local sh=vis*rh
    local sp=flr((inv.csel-1)/max(1,#rs-1)*(sh-4))
       line(lay.px1-3,cl0,lay.px1-3,cl0+sh-1,1)
       rectfill(lay.px1-4,cl0+sp,lay.px1-2,cl0+sp+3,7)
   end
  end

 elseif mo then
  -- ── machine panel ──
  local s1,s2=inv.mslots[1],inv.mslots[2]
  local my=cl0+6
  -- centre the three slots across the panel
  local mid=flr((lay.px0+lay.px1)/2)
  local ix_i=mid-24
  local ix_p=mid-6   -- process button (12px wide)
  local ix_o=mid+14

  -- label
  local nw=#mo.name*4
  print(mo.name,mid-flr(nw/2),cl0+1,5)

  -- input slot
  _sq(ix_i,my,sf==26 and blink_col()or 5)
  if(26==ic)rect(ix_i-1,my-1,ix_i+10,my+10,7)cx,cy=ix_i,my
  _dslot(s1,ix_i+1,my+1,ix_i+6,my+6)

  -- process button / progress bar
  local r=s1 and _mrcp(s1.name)
  if inv.mrunning then
   local fill=flr(inv.mtimer/60*11)
   rectfill(ix_p,my,ix_p+12,my+9,0)
   rect(ix_p,my,ix_p+12,my+9,5)
   if(fill>0)rectfill(ix_p+1,my+1,ix_p+fill,my+8,acc)
   local dot=flr(t/4)%3
   for d=0,2 do pset(ix_p+3+d*3,my+4,d<=dot and 7 or 3)end
   if(27==ic)rect(ix_p-1,my-1,ix_p+13,my+10,7)cx,cy=ix_p,my
  else
   rectfill(ix_p,my,ix_p+12,my+9,r and 1 or 0)
   rect(ix_p,my,ix_p+12,my+9,r and acc or 8)
   -- ▶ glyph
   print(r and"\x86"or"-",ix_p+4,my+2,r and acc or 5)
   if(27==sf)rect(ix_p-2,my-2,ix_p+14,my+11,blink_col())
   if(27==ic)rect(ix_p-1,my-1,ix_p+13,my+10,7)cx,cy=ix_p,my
  end

  -- output slot
  _sq(ix_o,my,sf==28 and blink_col()or 9)
  if(28==ic)rect(ix_o-1,my-1,ix_o+10,my+10,7)cx,cy=ix_o,my
  _dslot(s2,ix_o+1,my+1,ix_o+6,my+6)

 elseif lo then
  -- ── loot panel ──
  local my=cl0+6
  local mid=flr((lay.px0+lay.px1)/2)
  local lw=5*lay.sz-1   -- 5 slots total width
  local lx=mid-flr(lw/2)
  local nw=#lo.name*4
  print(lo.name,mid-flr(nw/2),cl0+1,5)
  for i=1,5 do
  local ix,ci=lx+(i-1)*lay.sz,i+25
   _sq(ix,my,sf==ci and blink_col()or 5)
   if ci==ic then rect(ix-1,my-1,ix+10,my+10,7)cx,cy=ix,my end
   _dslot(inv.lslots[i],ix+1,my+1,ix+6,my+6)
  end
 end

 -- ── swap ghost: floats near cursor ──
 if sf>0 and cx and cy then
  local hs=get_uslot(sf)
  if(hs)_dslot(hs,cx+6,cy-6,cx+10,cy-2)
 end

 -- ── tooltip bar ──
 local us=get_uslot(ic)
 local snm=rs[inv.csel]
 local ts
 if sf>0 and sf!=ic then ts="❎swap 🅾️back"
 elseif ic==16 then ts=snm and"❎craft "..snm or"nothing"
 elseif mo and ic==27 then ts=inv.mrunning and"processing..."or"❎run"
 elseif mo and ic==28 and inv.mslots[2] then ts="❎take"
 elseif us then
  ts=(sf>0 and sf==ic and ic<=15)
   and(us.tool and"❎equip"or"❎place")
   or us.name
 end
 if(ts)po(ts)
end

function blink_col()
 return rnd(split'0,7,6,12,14,15')
end

-- ── world helpers ─────────────────────────────────
function _faced_txty()
 local gx,gy=flr(pl_x/8)*8+flr(pl.facedx+.5)*8,flr(pl_y/8)*8+flr(pl.facedy+.5)*8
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