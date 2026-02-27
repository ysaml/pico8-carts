-- tool acts
function _act_col(h)collect_item(h)end
-- TODO: fix game design issue where scissors can pick up kelp leaf by making a new act function that spawns a new kelp object and need logic if the kelp is used
function _act_sci(h)h.use(h)spawn_ingr(h.x,h.y,"kelp_leaf",0)create_smoke(h.x,h.y,2)sfx(7)end

-- generic filter: checks obj's pikby list contains tool id, and obj is on floor
-- items declare pikby={1}  (1=gloves 2=net 3=scissors)
function _can_pick(i,id)
  local cp=itms[i.name] and itms[i.name].pikby
  if not cp then return false end
  for _,v in ipairs(cp)do if v==id then return true end end
  return false
end
function _flt_tool(id)return function(i)return _can_pick(i,id)end end

-- tools + special items (craft = recipe inputs; this key = output)
itms={
  gloves  ={spr=120,tool=true,id=1,filter=_flt_tool(1),act=_act_col,
            craft={{"plastic",4},{"paper",1}}},
  net     ={spr=123,tool=true,id=2,filter=_flt_tool(2),act=_act_col},
  scissors={spr=121,tool=true,id=3,filter=_flt_tool(3),act=_act_sci,
            craft={{"can",3}}},
  kelp    ={spr=105,stack=true,max_stack=10,pikby={1,3},
            craft={{"kelp_leaf",2}}},
}
-- register stackable items: "name,spr,max_stack,cat,pick_id"
-- cat: f=food  t=trash   pick_id: which tool id can collect it
-- to add a new item just append a pipe-segment here, nothing else needed
for _,d in ipairs(split2d(
  "kelp_leaf,24,5,f,2|celery,25,5,f,2|cabbage,26,5,f,2|peas,27,5,f,2|"..
  "plastic,8,8,t,2|paper,9,8,t,2|stick,10,10,t,2|can,11,10,t,2"))do
  itms[d[1]]={spr=d[2],stack=true,max_stack=d[3],cat=d[4],pikby={d[5]}}
end
-- auto-derive food, trash, crafts lists from itms
food,trash,crafts={},{},{}
for nm,def in pairs(itms)do
  if def.cat=="f"then add(food,nm)
  elseif def.cat=="t"then add(trash,nm)end
  if def.craft then add(crafts,{inp=def.craft,out={nm,1}})end
end
function spr_outline(s,x,y,f)
  all_colors_to(0)
  spr(s,x-1,y,1,1,f)spr(s,x+1,y,1,1,f)spr(s,x,y-1,1,1,f)spr(s,x,y+1,1,1,f)
  all_colors_to()spr(s,x,y,1,1,f)
end

function init_inv()
  inv={open=false,slots={},cur=1,cols=5,rows=3,
       placing=false,px=0,py=0,pslot=0,cd=0,swap_from=0,
       cslots={nil,nil,nil,nil}}
  for i=1,15 do inv.slots[i]=nil end
  -- slot 8=equip (tools only), slots 3/13=blocked
  inv_add("gloves") inv_add("net") inv_add("scissors")
end

function inv_tool()
  return inv.slots[8]
end

function get_uslot(i)
  return i<=15 and inv.slots[i] or inv.cslots[i-15]
end
function set_uslot(i,v)
  if i<=15 then inv.slots[i]=v elseif i<=19 then inv.cslots[i-15]=v end
end

function match_craft()
  local have,ht={},0
  for i=1,4 do local s=inv.cslots[i]
    if s then have[s.name]=(have[s.name]or 0)+s.n ht+=s.n end
  end
  for _,r in ipairs(crafts) do
    local need,nt={},0
    for _,q in ipairs(r.inp) do need[q[1]]=(need[q[1]]or 0)+q[2] nt+=q[2] end
    if ht==nt then
      local ok=true
      for nm,cnt in pairs(need) do if(have[nm]or 0)~=cnt then ok=false break end end
      if ok then return r end
    end
  end
end

function do_craft_from_slots()
  local r=match_craft()
  if not r then sfx(10)return end
  for _,q in ipairs(r.inp) do
    local rem=q[2]
    for i=1,4 do if rem<=0 then break end
      local s=inv.cslots[i]
      if s and s.name==q[1] then
        local t=min(s.n,rem) s.n-=t rem-=t
        if s.n<=0 then inv.cslots[i]=nil end
      end
    end
  end
  if inv_add(r.out[1],r.out[2])then sfx(6)else sfx(10)end
end

function inv_add(name,n)
  n=n or 1
  local def=itms[name]
  if not def then return false end
  local rem=n
  if def.stack then
    for i=1,15 do if rem<=0 then break end
      if i!=8 and i!=13 then
        local s=inv.slots[i]
        if s and s.name==name then
          local sp=(def.max_stack or 99)-s.n
          if sp>0 then local a=min(sp,rem) s.n+=a rem-=a end
        end
      end
    end
  end
  while rem>0 do
    local ok=false
    for i=1,15 do if rem<=0 then break end
      if i!=8 and i!=13 and not inv.slots[i] then
        local a=min(def.max_stack or 99,rem)
        inv.slots[i]={name=name,spr=def.spr,n=a,tool=def.tool,stack=def.stack}
        rem-=a ok=true
      end
    end
    if not ok then return false end
  end
  return true
end

function inv_rem(i,n)
  n=n or 1
  local s=inv.slots[i]
  if not s then return end
  s.n-=n
  if s.n<=0 then inv.slots[i]=nil end
end

function find_inv_item(name)
  for i=1,15 do local s=inv.slots[i]
    if s and s.name==name then return i end
  end
end

function upd_inv()
  inv.cd=max(0,inv.cd-1)
  if btn(4)and btn(5)and inv.cd<=0 then
    inv.placing=false inv.swap_from=0 inv.open=not inv.open inv.cd=15 return
  end
  if inv.open then upd_inv_menu()return end
  if inv.placing then upd_inv_place()return end
  upd_inv_tool()
end

function upd_inv_menu()
  if inv.cur<=15 then
    local col=(inv.cur-1)%inv.cols
    local row=flr((inv.cur-1)/inv.cols)
    local ocol,orow=col,row
    -- horizontal: skip col 2 on row 2 (slot 13 = player sprite)
    if btnp(0)then col-=1 if col<0 then col=4 end
      if col==2 and row==2 then col=1 end
    end
    if btnp(1)then col+=1 if col>4 then col=0 end
      if col==2 and row==2 then col=3 end
    end
    -- vertical: col 2 skips row 2 (slot 13)
    if btnp(2)then
      if row>0 then row-=1 end
    end
    if btnp(3)then
      if row<2 then row+=1
        if col==2 and row==2 then inv.cur=16+min(col,3) row=orow end
      else inv.cur=16+min(col,3) end
    end
    if inv.cur<=15 then inv.cur=row*inv.cols+col+1 end
  else
    if btnp(0)and inv.cur>16 then inv.cur-=1 end
    if btnp(1)and inv.cur<20 then inv.cur+=1 end
    if btnp(2)then
      local tgt=11+(inv.cur-16)
      if tgt==13 then tgt=12 end
      inv.cur=min(tgt,15)
    end
  end

  if btnp(5)and not btn(4)then
    if inv.cur==20 then
      if inv.swap_from>0 then inv.swap_from=0 else do_craft_from_slots()end
    elseif inv.swap_from>0 then
      local a=inv.swap_from
      if a==inv.cur then
        -- double-select: place mode for non-tool items on regular slots
        if inv.cur<=15 and inv.cur!=8 then
          local s=inv.slots[inv.cur]
          if s and not s.tool then
            inv.placing=true inv.pslot=inv.cur inv.open=false
            inv.px=flr(pl.x/8)*8 inv.py=flr(pl.y/8)*8
          end
        end
        inv.swap_from=0
      else
        local dst=inv.cur
        -- block dead slots and non-tools into equip slot
        if dst==13 then sfx(10)
        else
          local sa,sb=get_uslot(a),get_uslot(dst)
          if dst==8 and sa and not sa.tool then sfx(10)
          elseif a==8 and sb and not sb.tool then sfx(10)
          else
            local mx=(sa and itms[sa.name]and(itms[sa.name].max_stack or 99))or 99
            if sa and sb and sa.name==sb.name and sa.stack then
              local tot=sa.n+sb.n sb.n=min(tot,mx) set_uslot(dst,sb)
              local ov=tot-sb.n
              if ov>0 then sa.n=ov set_uslot(a,sa)else set_uslot(a,nil)end sfx(6)
            elseif dst>=16 and dst<=19 and sa and sa.n>1 then
              if sb==nil then
                set_uslot(dst,{name=sa.name,spr=sa.spr,n=1,tool=sa.tool,stack=sa.stack})
                sa.n-=1 set_uslot(a,sa)sfx(6)
              else sfx(10)end
            else
              set_uslot(a,sb)set_uslot(dst,sa)sfx(6)
            end
          end
        end
        inv.swap_from=0
      end
    else
      local s=get_uslot(inv.cur)
      if s then inv.swap_from=inv.cur end
    end
  end

  if btnp(4)and not btn(5)then
    if inv.swap_from>0 then inv.swap_from=0 else inv.open=false end
  end
end

function upd_inv_place()
  local dx,dy=0,0
  if btnp(0)then dx=-8 end if btnp(1)then dx=8 end
  if btnp(2)then dy=-8 end if btnp(3)then dy=8 end
  local nx,ny=flr((inv.px+dx)/8)*8,flr((inv.py+dy)/8)*8
  local ex,ey=nx+4-pl.x,ny+4-pl.y
  if ex*ex+ey*ey<=576 then inv.px=nx inv.py=ny end
  if btnp(5)then
    local s=inv.slots[inv.pslot]
    if s then
      if not item_at_grid(inv.px+4,inv.py+4)then
        inv_place(s.name,inv.px+4,inv.py+4)inv_rem(inv.pslot)sfx(6)
      else sfx(10)end
    end
    if not inv.slots[inv.pslot]then inv.placing=false end
  end
  if btnp(4)then inv.placing=false end
end

function upd_inv_tool()
  if not btnp(5)or btn(4)then return end
  local t=inv_tool()
  if t then
    local def=itms[t.name]
    if def then
      local hit=find_tool_target(def.filter)
      if hit then def.act(hit)end
    end
  end
  check_tile_interaction()
end

function find_tool_target(filter)
  local best,bd=nil,20
  for ingr in all(get_objs_in_room("ingr",rx,ry))do
    local dx,dy=ingr.x-pl.x,ingr.y-pl.y
    local d=sqrt(dx*dx+dy*dy)
    if d<bd then
      local ok=true
      if abs(pl.facedx)>0.1 then ok=ok and dx*pl.facedx>0 end
      if abs(pl.facedy)>0.1 then ok=ok and dy*pl.facedy>0 end
      if ok and(not filter or filter(ingr))then best,bd=ingr,d end
    end
  end
  return best
end

function item_at_grid(gx,gy)
  local gx2,gy2=flr(gx/8)*8,flr(gy/8)*8
  for ingr in all(get_objs_in_room("ingr",rx,ry))do
    if flr(ingr.x/8)*8==gx2 and flr(ingr.y/8)*8==gy2 then return true end
  end
  return false
end

function collect_item(hit)
  if inv_add(hit.name)then
    create_bubble(hit.x,hit.y,3)
    del(pl.ingr,hit)del(pl.ingr_nam,hit.name)
    delete_registered(hit)sfx(6)return true
  end
  return false
end

function inv_place(name,x,y)
  if name=="kelp"then create_kelp(x,y)else spawn_ingr(x,y,name,0)end
end

-- check faced tile for chest/rare_item interaction (works with or without tool)
function check_tile_interaction()
  local hit=find_tool_target(function(i)
    local tt=get_tile_type(i.x,i.y)
    return tt=="chest" or tt=="rare_item"
  end)
  if not hit then
    -- also check the tile the player faces directly
    local cx,cy=pl.x+pl.facedx*12,pl.y+pl.facedy*12
    local tt=get_tile_type(cx,cy)
    if tt=="chest" then
      mset(flr(cx/8),flr(cy/8),0)
      if inv_add(rnd(trash))then create_bubble(cx,cy,5)sfx(8)end
    elseif tt=="rare_item" then
      local tx,ty=flr(cx/8),flr(cy/8)
      local tile=mget(tx,ty) mset(tx,ty,0)
      local item=(food)[(tile-112)%4+1]
      if inv_add(item)then create_bubble(cx,cy,4)sfx(9)end
    end
  end
end

function draw_held_tool()
  if not pl then return end
  local tool=inv_tool()
  -- tool-specific item highlight
  if tool then
    local def=itms[tool.name]
    spr_outline(tool.spr,pl.faceleft and pl.x+2 or pl.x-9,pl.y-8+sin(t*0.02)*1.5,pl.faceleft)
    if def and def.filter then
      local hit=find_tool_target(def.filter)
      if hit then rect(hit.x-4,hit.y-4,hit.x+3,hit.y+3,rnd(split'0,7,6,12,14,15'))end
    end
  end
  -- tile interaction highlight (always, regardless of tool)
  local cx,cy=pl.x+pl.facedx*12,pl.y+pl.facedy*12
  local tt=get_tile_type(cx,cy)
  if tt then
    local tx,ty=flr(cx/8)*8,flr(cy/8)*8
    rect(tx,ty,tx+7,ty+7,tt=="chest" and 10 or 11)
  end
end

function draw_place_cursor()
  local cx,cy=flr(pl.x/8)*8,flr(pl.y/8)*8
  for gx=cx-24,cx+24,8 do for gy=cy-24,cy+24,8 do
    local dx,dy=gx+4-pl.x,gy+4-pl.y
    if dx*dx+dy*dy<=576 then
      local col=(t+gx*0.5+gy*0.3)%30<15 and 7 or 6
      pset(gx,gy,col)pset(gx+7,gy,col)pset(gx,gy+7,col)pset(gx+7,gy+7,col)
    end
  end end
  local x,y=inv.px,inv.py
  local c=(t%30<20)and 7 or 6
  rectfill(x+1,y+1,x+6,y+6,1)rect(x,y,x+7,y+7,c)
  local s=inv.slots[inv.pslot]
  if s then spr_outline(s.spr,x,y)po(s.n,x+4,y+4)end
end

function draw_inv_hud()
  if inv.open then draw_inv_menu()
  elseif not inv.placing then
    local tool=inv_tool()
    if tool then rectfill(1,1,10,10,0)spr(tool.spr,2,2)po(tool.name,13,2)end
  end
  if inv.placing then po("❎:place 🅾️:cancel")end
end

function draw_inv_menu()
  local sz,ox,oy,s_item,s_x,s_y=10,40,32,nil,0,0
  rectfill(34,26,93,75,0)rect(35,27,92,74,7)
  for i=1,15 do
    local c,r=(i-1)%inv.cols,flr((i-1)/inv.cols)
    local ix,iy=ox+c*sz,oy+r*sz
    if i==13 then
      -- player sprite below equip slot
      spr(32,ix,iy)
    else
      local s=inv.slots[i]
      if i==8 then rect(ix,iy,ix+7,iy+7,(t%20<10)and 10 or 9)end
      if i==inv.swap_from then
        rect(ix-2,iy-2,ix+9,iy+9,(t%20<10)and 10 or 9)
      end
      if i==inv.cur then
        rect(ix-1,iy-1,ix+8,iy+8,7)
        s_item=s
        s_x, s_y = ix, iy
      end
      if s then spr_outline(s.spr,ix,iy)if s.n>1 then po(s.n,ix+4,iy+4)end end
    end
  end
  if s_item then
    local lbl=s_item.name
    if s_item.tool then lbl=lbl.." (tool)" end
    po(lbl,s_x+5,s_y-4)
  elseif inv.cur==8 then
    po("[equip]",s_x+5,s_y-4)
  end
  local matched=match_craft()
  for i=1,5 do
    local ix,iy,ci=40+(i-1)*10,62,i+15
    local s=inv.cslots[i]
    rect(ix,iy,ix+7,iy+7,5)
    if ci==inv.swap_from then rect(ix-1,iy-1,ix+9,iy+9,(t%20<10)and 10 or 9)end
    if ci==inv.cur then rect(ix-1,iy-1,ix+8,iy+8,7)end
    if s then spr_outline(s.spr,ix,iy)if s.n>1 then po(s.n)end end
  end
  local mc=matched and 11 or 5
  po(">",78+sin(t*0.01)*2,64,mc)
  if matched then
    local od=itms[matched.out[1]]
    if od then spr_outline(od.spr,83,70)if matched.out[2]>1 then po(matched.out[2])end end
  end
  if inv.swap_from>0 then
    if inv.swap_from==inv.cur then
      local s=get_uslot(inv.cur)
      if s and not s.tool and inv.cur!=8 then po("❎:place")end
    else po("❎:swap 🅾️:back")end
  elseif inv.cur==20 then
    po(matched and"❎"..matched.out[1]or"no match",nil,nil,mc)
  elseif inv.cur>=16 then
    local s=inv.cslots[inv.cur-15]if s then po(s.name)end
  end
end