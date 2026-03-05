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
 _rw_slots(inv.slots,SAVE_INV_OFF,SAVE_INV_N,true)
 _rw_slots(inv.cslots,SAVE_CRAFT_OFF,SAVE_CRAFT_N,true)
end

function load_inv()
 _rw_slots(inv.slots,SAVE_INV_OFF,SAVE_INV_N)
 _rw_slots(inv.cslots,SAVE_CRAFT_OFF,SAVE_CRAFT_N)
end

function init_inv()
 inv={open=false,slots={},cur=1,cols=5,placing=false,pslot=0,cd=0,swap_from=0,cslots={},eq=1,mobj=nil,mslots={},mrunning=false,mtimer=0,lobj=nil,lslots={}}
 inv_add"net"
end

function _act_col(h)
 local def=itms[h.name]
 if def and def.loot then
  h.use(h) create_smoke(h.x,h.y,2)
 else collect_item(h) end
end

function _act_sci(h)
 if(not crop_defs[h.name])return
 h.use(h)
 create_smoke(h.x,h.y,2)
end

function _act_brk(h)
 create_smoke(h.x,h.y,3)
end

function _flt_blk(i)
 local d=itms[i.name]
 return d and d.block
end

function _flt_net(i)
 local d=itms[i.name]
 return d and not d.tool and not d.util and not crop_defs[i.name]
end
itms={}
_util_recipes=nil
local _a={_act_col,_act_sci,_act_brk}
local _f={function(i)return crop_defs[i.name]and i.can_pick end,_flt_blk,_flt_net}
for d in all(split2d(catalog_item_rows_raw or ""))do
 local k,s,fl=d[1],tonum(d[2])or 0,tonum(d[3])or 0
 local t={spr=s}
 if(fl&1>0)t.stack=true
 if(fl&2>0)t.tool,t.filter,t.act=true,_f[tonum(d[6])],_a[tonum(d[7])]
 if(fl&4>0)t.block=true
 if(fl&8>0)t.util,t.recipes,t.cat=true,{},"u"
 if(d[4]and d[4]!="")t.cat=d[4]
 if(d[8]and d[8]!="")t.loot=d[8]
  if k=="hammer" then
   t.filter=nil
   t.act=nil
  end
 itms[k]=t
end
for d in all(split2d(catalog_craft_rows_raw or ""))do
 local o=itms[d[1]]
 if o then
  if not o.craft then o.craft={}end
  add(o.craft,{d[2],tonum(d[3])or 1})
 end
end
for d in all(split2d(catalog_util_rows_raw or ""))do
 local o=itms[d[1]]
 if o then
  if not o.recipes then o.recipes={}end
  o.recipes[d[2]]={d[3],tonum(d[4])or 1}
 end
end

-- inv_tool now returns the currently equipped inventory slot
function inv_tool()return inv.slots[inv.eq]end

-- slot index map: 1-15=inv, 16-19=craft, 20=craft btn
function get_uslot(i)
 if inv.lobj and i>=26 and i<=30 then return inv.lslots[i-25]end
 if inv.mobj then
  if i==26 then return inv.mslots[1]end
  if i==28 then return inv.mslots[2]end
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
 elseif i<=19 then inv.cslots[i-15]=v
 end
end

function match_craft()
 local have,best,best_n={},nil,-1
 for i=1,4 do
  local s=inv.cslots[i]
  if s then have[s.name]=(have[s.name]or 0)+1 end
 end
 for nm,def in pairs(itms)do
  local inp=def and def.craft
  if inp then
   local r={inp=inp,out={nm,1}}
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
 if inv_add(r.out[1],r.out[2])then sfx(3)else sfx(10)end
end

function inv_add(name,n)
 n=n or 1
 local def=itms[name]
 local rem,sl=n,inv.slots
 if def.stack then
  for i=1,15 do
   if(rem<=0)break
  local s=sl[i]
  if s and s.name==name then
   local sp=9-s.n
   if sp>0 then local a=min(sp,rem)s.n+=a rem-=a end
  end
  end
 end
 while rem>0 do
  local ok=false
  for i=1,15 do
   if(rem<=0)break
  if not sl[i] then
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

function _mrcp(n)
 local d=inv.mobj and itms[inv.mobj.name]
 return(d and d.recipes or {})[n]
end

-- helper: clear machine UI state, return any slots to inventory
local function _mach_close()
 if not inv.mobj then return end
 if inv.mslots[1]then inv_add(inv.mslots[1].name,inv.mslots[1].n)end
 if inv.mslots[2]then inv_add(inv.mslots[2].name,inv.mslots[2].n)end
 inv.mobj,inv.mslots,inv.mrunning,inv.mtimer=nil,{},false,0
end

-- loot container storage
loot_data={}
function _loot_key(tx,ty)return tx..","..ty end

local function _loot_close()
 if not inv.lobj then return end
 local key=_loot_key(inv.lobj.tx,inv.lobj.ty)
 loot_data[key]={}
 for i=1,5 do loot_data[key][i]=inv.lslots[i]end
 inv.lobj,inv.lslots=nil,{}
end

function _close_inv()
 _mach_close()
 _loot_close()
 inv.open,inv.placing,inv.swap_from=false,false,0
 if inv.cur>=26 then inv.cur=1 end
end