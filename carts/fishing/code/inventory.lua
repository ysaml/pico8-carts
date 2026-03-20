catalog_ensure()

function _mk_slot(nm,d,n)return{name=nm,spr=d.spr,n=n,stack=d.stack}end

-- ── catalog ───────────────────────────────────────
itms,itms_order={},{}

for d in all(split2d(catalog_item_rows_raw))do
 local k,s,fl=d[1],tonum(d[2])or 0,tonum(d[3])or 0
 local t={spr=s}
 if(band(fl,1)>0)t.stack=true
 if(band(fl,4)>0)t.block=true
 if(d[4]and d[4]!="")t.cat=d[4]
 if(d[8]and d[8]!="")t.loot=d[8]
 itms[k]=t add(itms_order,k)
end
-- ── slot accessors ────────────────────────────────
local _loot_caps={
 shelf=3,
 chest=5,
 trashbin=3
}
function get_uslot(i)
 if(i<=15)return inv.slots[i]
 if(inv.lobj and i>=26 and i<=25+(inv.lcap or 5))return inv.lslots[i-25]
end

function set_uslot(i,v)
 if(i<=15)inv.slots[i]=v return
 if(inv.lobj and i>=26 and i<=25+(inv.lcap or 5))then inv.lslots[i-25]=v return end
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

-- ── loot ────────────────────────────────────────────
function _inv_have()
 local have={}
 for i=1,15 do
  local s=inv.slots[i]
  if(s)have[s.name]=(have[s.name]or 0)+s.n
 end
 return have
end



loot_data={}

function _loot_key(tx,ty)return tx..","..ty end

local _chest_pool=split"shell,kelp_leaf,kelp_seed,urchin_roe,dead_fish,alloy_dust,,kelp_rope,treat,plastic_paste,alloy_dust,"
local function _roll_chest_loot()
 local ls={}
 local ct=2+flr(rnd'3')
 for i=1,ct do
  local nm=rnd(_chest_pool)
  local d=itms[nm]
  if(d)ls[i]=_mk_slot(nm,d,d.stack and 1+flr(rnd'3') or 1)
 end
 return ls
end



local function _loot_close()
 if(not inv.lobj)return
 local key=_loot_key(inv.lobj.tx,inv.lobj.ty)
 loot_data[key]={}
 if(inv.lobj.name!="trashbin")for i=1,(inv.lcap) do local s=inv.lslots[i]if(s)loot_data[key][i]=s end
 inv.lobj,inv.lslots,inv.lcap=nil,{},nil
end

function _close_inv()
 _loot_close()
 inv.open,inv.placing,inv.swap_from=false,false,0
 if(inv.cur>=26)inv.cur=1
end



function open_loot(tx,ty,lname)
 inv.lobj={name=lname,tx=tx,ty=ty}
 inv.lcap=_loot_caps[lname]
 local key=_loot_key(tx,ty)
 if not loot_data[key]then
  loot_data[key]=lname=="chest" and _roll_chest_loot() or {}
 end
 inv.lslots={}
 for i=1,inv.lcap do inv.lslots[i]=loot_data[key][i] end
 inv.swap_from,inv.open=0,true
 if(inv.cur==16)inv.cur=inv.last_inv or 1
 sfx'14'
end

-- ── update ────────────────────────────────────────
function upd_inv()
 inv.cd=max(0,inv.cd-1)
 if  btn'5'and inv.cd<=0 then
    
  inv.cd=15
  if inv.open then _close_inv() sfx'16'
  else inv.open,inv.placing,inv.swap_from=true,false,0 sfx'15'
  end
  return
 end
 if(inv.open)return upd_inv_menu()
 if(inv.placing)return upd_inv_place()
 upd_chest_interact()
end

function upd_chest_interact()
 if btnp'4' then
  local sp=mget(tx,ty)
  local nm=_loot_map[sp]
  if nm=="chest" then
   open_loot(tx,ty,nm)
   return
  end
  -- check for items on the ground
  local gx,gy=tx*8+4,ty*8+4
  for ingr in all(objs.ingr)do
   local igx,igy=flr((ingr.x+4)/8)*8,flr((ingr.y+4)/8)*8
   if igx==tx*8 and igy==ty*8 then
    if collect_item(ingr)then return end
   end
  end
 end
end

function get_interactable_at_facing()
 local sp=mget(tx,ty)
 local nm=_loot_map[sp]
 if nm=="chest" then return true end
 -- check for items on the ground
 for ingr in all(objs.ingr)do
  local igx,igy=flr((ingr.x+4)/8)*8,flr((ingr.y+4)/8)*8
  if igx==tx*8 and igy==ty*8 then
   return true
  end
 end
 return false
end

function upd_inv_menu()
 local ic=inv.cur
 local lo=inv.lobj
 local lic=inv.last_inv or 11
 local lcol=(lic-1)%5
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
   elseif lo then inv.cur=26+min(col,(inv.lcap or 5)-1)
   end
  end
  if(inv.cur<=15)inv.cur=row*5+col+1 inv.last_inv=inv.cur

 elseif ic>=26 then
  if lo then
   local cap=inv.lcap or 5
   local col=ic-26
   if(btnp'0')col=(col+cap-1)%cap
   if(btnp'1')col=(col+1)%cap
    if(btnp'2')then
     inv.cur=11+col
     inv.last_inv=inv.cur
    else
     inv.cur=col+26
    end
  end
 end

 ic=inv.cur

 -- ── actions ──
 if btnp'4' then 
    sfx'6'
  if inv.swap_from>0 then
   local a=inv.swap_from
   if a==ic then
    if ic<=15 then
      local s=inv.slots[ic]
      if s then
        inv.placing,inv.pslot,inv.open=true,ic,false
        _loot_close'' 
      end
    end
    inv.swap_from=0
   else
    local sa,sb=get_uslot(a),get_uslot(ic)
    if sa and sb and sa.name==sb.name and sa.stack then
     local tot=sa.n+sb.n
     sb.n=min(tot,9)set_uslot(ic,sb)
     local ov=tot-sb.n
     if ov>0 then sa.n=ov set_uslot(a,sa) else set_uslot(a,nil) end
    else
     set_uslot(a,sb)set_uslot(ic,sa)
    end
    inv.swap_from=0
   end
  else
   if get_uslot(ic) and(ic<=15 or ic==26 or ic==28 or(lo and ic>=26 and ic<=25+(inv.lcap or 5)))then
    inv.swap_from=ic
   end
  end
 end

 if btnp'5' then
  if inv.swap_from>0 then inv.swap_from=0
  else _close_inv() end
 end
end

function upd_inv_place()
 local gx,gy=tx*8,ty*8
 if btnp'4' then
  local s=get_uslot(inv.pslot)
  if s then
   if not item_at_grid(gx,gy)then
     inv_place(s.name,gx+4,gy+4)
     s.n-=1 
     set_uslot(inv.pslot,s.n>0 and s or nil)
   else sfx(10)end
  end
  if(not get_uslot(inv.pslot))_close_inv()
 end
 if(btnp'5')_close_inv()
end


-- ── draw ─────────────────────────────────────────
-- draw one 10×10 inventory square (slot bg + border)
local function _sq(ix,iy,bc)
--  rectfill(ix,iy,ix+9,iy+9,1)
 rect(ix,iy,ix+9,iy+9,bc or 5)      
end

-- draw item content inside a slot (sprite + count)
function _dslot(s,x,y,nx,ny)
 if s then
  spr_outline(s.spr,x,y)
  if(s.n>1)po(s.n,x+(nx or 4),y+(ny or 4),7,0)
 end
end

function _fish_stats()
 local n,hs,gs=0,0,0
 if(not objs or not objs.en)return 0,0,0
 for f in all(objs.en)do
   n+=1 hs+=f.happy gs+=f.hunger
 end
 if(n>0)hs,gs=hs/n,gs/n
 return n,flr(hs+.5),flr(gs+.5)
end

function draw_inv_menu()
 local ic,sf,lo=inv.cur,inv.swap_from,inv.lobj
 local cx,cy
 rectfill(14,9,113,lo and 76 or 119,0)

 for i=1,15 do
  local c,r=(i-1)%5,flr((i-1)/5)
  local ix,iy=19+c*11,14+r*11
  _sq(ix,iy,i==sf and blink_col()or 5)
  if(i==ic)rect(ix-1,iy-1,ix+10,iy+10,7)cx,cy=ix,iy
  _dslot(inv.slots[i],ix+1,iy+1,5,5)
 end

 -- ── fish stats (right of inventory grid) ──
 local n,ha,hu=_fish_stats()
 print("fish  ="..n,75,14,12)
 print("happy %"..ha,75,22,6)
 print("hungr %"..hu,75,30,6)

 if lo then
  local my=52
  local cap=inv.lcap or 5
  local sx=19
  for i=1,cap do
   local ix,ci=sx+(i-1)*11,i+25
   _sq(ix,my,sf==ci and blink_col()or 5)
   if(ci==ic)rect(ix-1,my-1,ix+10,my+10,7)cx,cy=ix,my
   _dslot(inv.lslots[i],ix+1,my+1,5,5)
  end
  local nx=sx+cap*11+2
  print(lo.name,19,67,5)
 end

 if(sf>0 and cx and cy)then
  local hs=get_uslot(sf)
  if(hs)_dslot(hs,cx+6,cy-6,4,4)
 end

 local us=get_uslot(inv.cur)
 if(us and inv.cur!=16)po(us.name)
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
 local sp,key=mget(tx,ty),_loot_key(tx,ty)
 local nm=_wall_map[sp]or _loot_map[sp]
 if(not nm)return false
 if loot_data[key]then
  for i=1,5 do
   local s=loot_data[key][i]
   if(s)spawn_o(tx*8+4,ty*8+4,s.name,-1)
  end
  loot_data[key]=nil
 end
 mset(tx,ty,17)
 spawn_o(tx*8+4,ty*8+4,nm,-1)
 create_smoke(tx*8+4,ty*8+4,5)
 return true
end

function item_at_grid(gx,gy)
 local gx2,gy2=flr((gx+4)/8)*8,flr((gy+4)/8)*8
 for ingr in all(objs.ingr)do
  if(flr(ingr.x/8)*8==gx2 and flr(ingr.y/8)*8==gy2)return true
 end
  if(fget(mget(flr(gx/8),flr(gy/8)),0))return true
 return false
end

function collect_item(hit)
 local cd=crop_defs[hit.name]
 if inv_add(hit.name)then
  del(pl.ingr,hit)delete_registered(hit)sfx'6'
  return true
 end
 if(cd and cd.fruit and hit.can_pick)spawn_o(hit.x,hit.y,cd.fruit)
 return false
end

function inv_place(name,x,y)
 local def=itms[name]
 if def and(def.cat=="w"or def.loot)then
  sfx'8'
  mset(tx,ty,def.spr)
 elseif crop_defs[name]then
  create_crop(x,y,name)
 else
  local o=spawn_o(x,y,name,-1)
  if(o)o.can_pick=not(def and def.block)
 end
  sfx'11'
end

function draw_place_cursor()
 
 local gx,gy=tx*8,ty*8
 rect(gx,gy,gx+7,gy+7,blink_col())
 local s=get_uslot(inv.pslot)
 if(s)spr_outline(s.spr,gx,gy-2)po(s.n,gx+4,gy+4)
end

function draw_interactable_highlight()
 if get_interactable_at_facing()then
  local gx,gy=tx*8,ty*8
  rect(gx,gy,gx+7,gy+7,blink_col())
 end
end