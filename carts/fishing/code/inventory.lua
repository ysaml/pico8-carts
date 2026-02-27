-- inventory system
-- tools: gloves spr 120 (food grabber), net spr 119 (trash net), scissors spr 121 (kelp cutter)

itms = {
  gloves      = { spr=120, tool=true, use="food"  },
  net         = { spr=119, tool=true, use="trash" },
  scissors    = { spr=121, tool=true, use="kelp"  },
  kelp        = { spr=105, stack=true, max_stack=10 },
  kelp_leaf   = { spr=24,  stack=true, max_stack=5  },
  celery      = { spr=25,  stack=true, max_stack=5  },
  cabbage     = { spr=26,  stack=true, max_stack=5  },
  peas        = { spr=27,  stack=true, max_stack=5  },
  plastic     = { spr=8,   stack=true, max_stack=8  },
  paper       = { spr=9,   stack=true, max_stack=8  },
  cigarette   = { spr=10,  stack=true, max_stack=10 },
  can         = { spr=11,  stack=true, max_stack=10 },
}

-- crafting recipes: { inp={{name,count},...}, out={name,count} }
-- scissors is craftable, giving players a progression goal
crafts = {
  { inp={{"can",3}},                     out={"scissors",1} },
  { inp={{"plastic",4},{"paper",1}},     out={"gloves",1}   },
  { inp={{"plastic",3},{"kelp_leaf",2}}, out={"net",1}      },
  { inp={{"kelp_leaf",4}},               out={"kelp",3}     },
}

function init_inv()
  inv = {
    open=false, slots={}, cur=1,
    cols=5, rows=3, atool=0,
    placing=false, px=0, py=0, pslot=0, cd=0,
    swap_from=0,      -- slot selected for move/swap (0=none)
    craft_open=false, -- crafting panel visible
    craft_sel=1,      -- selected recipe index
  }
  for i=1,15 do inv.slots[i]=nil end
  -- start with grabber (food) and net (trash); scissors is craftable
  inv_add("gloves")
  inv_add("net")
  inv.atool = 1
end

function inv_add(name, n)
  n = n or 1
  local def = itms[name]
  if not def then return false end
  local remaining = n
  if def.stack then
    for i=1,15 do
      if remaining<=0 then break end
      local s=inv.slots[i]
      if s and s.name==name then
        local mx=def.max_stack or 99
        local space=mx-s.n
        if space>0 then
          local amt=min(space,remaining)
          s.n+=amt remaining-=amt
        end
      end
    end
  end
  while remaining>0 do
    for i=1,15 do
      if remaining<=0 then break end
      if not inv.slots[i] then
        local mx=def.max_stack or 99
        local amt=min(mx,remaining)
        inv.slots[i]={name=name,spr=def.spr,n=amt,tool=def.tool,stack=def.stack}
        remaining-=amt
      end
    end
    if remaining>0 then return false end
  end
  return true
end

function inv_rem(i, n)
  n = n or 1
  local s=inv.slots[i]
  if not s then return end
  s.n-=n
  if s.n<=0 then
    if inv.atool==i then inv.atool=0 end
    inv.slots[i]=nil
  end
end

function inv_tool()
  return inv.atool>0 and inv.slots[inv.atool] or nil
end

-- true if player has all ingredients for recipe r
function can_craft(r)
  for _,req in ipairs(r.inp) do
    local have=0
    for i=1,15 do
      local s=inv.slots[i]
      if s and s.name==req[1] then have+=s.n end
    end
    if have<req[2] then return false end
  end
  return true
end

-- consume ingredients and produce output for recipe at index idx
function do_craft(idx)
  local r=crafts[idx]
  if not r or not can_craft(r) then sfx(10) return end
  for _,req in ipairs(r.inp) do
    local rem=req[2]
    for i=1,15 do
      if rem<=0 then break end
      local s=inv.slots[i]
      if s and s.name==req[1] then
        local take=min(s.n,rem)
        inv_rem(i,take)
        rem-=take
      end
    end
  end
  if inv_add(r.out[1],r.out[2]) then sfx(6) else sfx(10) end
end

-------------------------------
-- update
-------------------------------

function upd_inv()
  inv.cd=max(0,inv.cd-1)
  -- toggle with o+x simultaneously
  if btn(4) and btn(5) and inv.cd<=0 then
    inv.placing=false inv.craft_open=false inv.swap_from=0
    inv.open=not inv.open inv.cd=15
    return
  end
  if inv.open then
    if inv.craft_open then upd_inv_craft()
    else upd_inv_menu() end
    return
  end
  if inv.placing then upd_inv_place() return end
  upd_inv_tool()
end

function upd_inv_menu()
  if btnp(0) then inv.cur-=1 end
  if btnp(1) then inv.cur+=1 end
  if btnp(3) then inv.cur+=inv.cols end
  -- up from top row opens crafting panel; otherwise moves up
  if btnp(2) then
    if inv.cur<=inv.cols then
      inv.craft_open=true inv.craft_sel=1 inv.swap_from=0
    else
      inv.cur-=inv.cols
    end
  end
  inv.cur=mid(1,inv.cur,15)

  -- ❎ press: select / swap / place
  if btnp(5) and not btn(4) then
    if inv.swap_from>0 then
      local a=inv.swap_from
      if a==inv.cur then
        -- second press on same slot: enter placement mode (double-press to place)
        local s=inv.slots[a]
        if s and not s.tool then
          inv.placing=true inv.pslot=a inv.open=false
          inv.px=flr(pl.x/8)*8 inv.py=flr(pl.y/8)*8
        end
        inv.swap_from=0
      else
        -- second press on different slot: swap the two slots
        inv.slots[a],inv.slots[inv.cur]=inv.slots[inv.cur],inv.slots[a]
        if inv.atool==a then inv.atool=inv.cur
        elseif inv.atool==inv.cur then inv.atool=a end
        inv.swap_from=0 sfx(6)
      end
    else
      local s=inv.slots[inv.cur]
      if s then
        if s.tool then
          -- equip as active tool
          inv.atool=inv.cur inv.open=false sfx(6)
        else
          -- first press: mark slot for swap / placement
          inv.swap_from=inv.cur
        end
      end
    end
  end

  -- 🅾️ press: cancel swap or close inventory
  if btnp(4) and not btn(5) then
    if inv.swap_from>0 then inv.swap_from=0
    else inv.open=false end
  end
end

function upd_inv_craft()
  if btnp(2) then inv.craft_sel=max(1,inv.craft_sel-1) end
  if btnp(3) then inv.craft_sel=min(#crafts,inv.craft_sel+1) end
  if btnp(5) and not btn(4) then do_craft(inv.craft_sel) end
  if btnp(4) and not btn(5) then inv.craft_open=false end
end

function upd_inv_place()
  local ndx,ndy=0,0
  if btnp(0) then ndx=-8 end if btnp(1) then ndx=8 end
  if btnp(2) then ndy=-8 end if btnp(3) then ndy=8 end
  local nx,ny=inv.px+ndx,inv.py+ndy
  nx=flr(nx/8)*8 ny=flr(ny/8)*8
  local dx=nx+4-pl.x local dy=ny+4-pl.y
  if dx*dx+dy*dy<=576 then inv.px=nx inv.py=ny end
  if btnp(5) then
    local s=inv.slots[inv.pslot]
    if s then
      if not item_at_grid(inv.px+4,inv.py+4) then
        inv_place(s.name,inv.px+4,inv.py+4)
        inv_rem(inv.pslot) sfx(6)
      else sfx(10) end
    end
    if not inv.slots[inv.pslot] then inv.placing=false end
  end
  if btnp(4) then inv.placing=false end
end

-- find first inventory slot containing name
function find_inv_item(name)
  for i=1,15 do
    local s=inv.slots[i]
    if s and s.name==name then return i end
  end
  return nil
end

-- true if any placed ingredient occupies grid cell containing (gx,gy)
function item_at_grid(gx,gy)
  local gx2=flr(gx/8)*8 local gy2=flr(gy/8)*8
  for ingr in all(get_objs_in_room("ingr",rx,ry)) do
    if flr(ingr.x/8)*8==gx2 and flr(ingr.y/8)*8==gy2 then return true end
  end
  return false
end

function inv_place(name,x,y)
  if name=="kelp" then create_kelp(x,y)
  else spawn_ingr(x,y,name,0) end
end

-- find nearest ingr in facing direction matching optional filter
function find_tool_target(filter)
  local best,bd=nil,20
  for ingr in all(get_objs_in_room("ingr",rx,ry)) do
    local dx=ingr.x-pl.x local dy=ingr.y-pl.y
    local d=sqrt(dx*dx+dy*dy)
    if d<bd then
      local ok=true
      if abs(pl.facedx)>0.1 then ok=ok and (dx*pl.facedx>0) end
      if abs(pl.facedy)>0.1 then ok=ok and (dy*pl.facedy>0) end
      if ok and (not filter or filter(ingr)) then best,bd=ingr,d end
    end
  end
  return best
end

-- shared logic: add a ground item to inventory and remove it from the world
function collect_item(hit)
  if inv_add(hit.name) then
    create_bubble(hit.x,hit.y,3)
    if hit.flw then del(pl.ingr,hit) del(pl.ingr_nam,hit.name) end
    delete_registered(hit) sfx(6)
    return true
  end
  return false
end

function upd_inv_tool()
  if not btnp(5) or btn(4) then return end
  local tool=inv_tool()
  if not tool then return end

  local use=tool.use or tool.name
  if use=="food" then
    -- gloves: pick up food items only
    local hit=find_tool_target(function(i) return i.flr and i.isfood and not i.flw end)
    if hit then collect_item(hit) end

  elseif use=="trash" then
    -- net: pick up trash items only
    local hit=find_tool_target(function(i) return i.flr and not i.isfood and not i.flw end)
    if hit then collect_item(hit) end

  elseif use=="kelp" then
    -- scissors: cut kelp into kelp_leaf
    local hit=find_tool_target(function(i) return i.name=="kelp" and i.flr end)
    if hit then
      hit.eat(hit) spawn_ingr(hit.x,hit.y,"kelp_leaf",0)
      create_smoke(hit.x,hit.y,2) sfx(7)
    end
  end

  check_tile_interaction(tool)
end

function check_tile_interaction(tool)
  local cx=pl.x+pl.facedx*12
  local cy=pl.y+pl.facedy*12
  local tt=get_tile_type(cx,cy)
  if tt=="chest" then
    local tx,ty=flr(cx/8),flr(cy/8)
    mset(tx,ty,0)
    local rewards={"kelp","plastic","paper","cigarette","can"}
    if inv_add(rnd(rewards)) then create_bubble(cx,cy,5) sfx(8) end
  elseif tt=="rare_item" then
    local tx,ty=flr(cx/8),flr(cy/8)
    local tile=mget(tx,ty)
    mset(tx,ty,0)
    local rare={"kelp_leaf","celery","cabbage","peas"}
    local item=rare[(tile-112)%#rare+1]
    if inv_add(item) then create_bubble(cx,cy,4) sfx(9) end
  end
end

-------------------------------
-- draw
-------------------------------

-- held tool floating above player (world-space; called before camera())
function draw_held_tool()
  if not pl then return end
  local tool=inv_tool()
  if not tool then return end
  local tx=pl.faceleft and pl.x+2 or pl.x-9
  local ty=pl.y-8+sin(t*0.02)*1.5
  -- outline
  all_colors_to(0)
  spr(tool.spr,tx-1,ty,1,1,pl.faceleft)
  spr(tool.spr,tx+1,ty,1,1,pl.faceleft)
  spr(tool.spr,tx,ty-1,1,1,pl.faceleft)
  spr(tool.spr,tx,ty+1,1,1,pl.faceleft)
  all_colors_to()
  spr(tool.spr,tx,ty,1,1,pl.faceleft)

  -- highlight nearest valid target based on tool type
  local use=tool.use or tool.name
  local filter
  if use=="food" then
    filter=function(i) return i.flr and i.isfood and not i.flw end
  elseif use=="trash" then
    filter=function(i) return i.flr and not i.isfood and not i.flw end
  elseif use=="kelp" then
    filter=function(i) return i.name=="kelp" and i.flr end
  end
  if filter then
    local hit=find_tool_target(filter)
    if hit then
      rect(hit.x-4,hit.y-4,hit.x+3,hit.y+3,rnd(split'0,7,6,12,14,15'))
    end
  end

  show_tile_interaction_hint(tool)
end

function show_tile_interaction_hint(tool)
  local cx=pl.x+pl.facedx*12
  local cy=pl.y+pl.facedy*12
  local tt=get_tile_type(cx,cy)
  if tt=="chest" then
    local tx,ty=flr(cx/8)*8,flr(cy/8)*8
    rect(tx,ty,tx+7,ty+7,10)
  elseif tt=="rare_item" then
    local tx,ty=flr(cx/8)*8,flr(cy/8)*8
    rect(tx,ty,tx+7,ty+7,11)
  end
end

function draw_place_cursor()
  -- draw grid dots within 24px radius of player
  local cx,cy=flr(pl.x/8)*8,flr(pl.y/8)*8
  for gx=cx-24,cx+24,8 do
    for gy=cy-24,cy+24,8 do
      local dx=gx+4-pl.x local dy=gy+4-pl.y
      if dx*dx+dy*dy<=576 then
        local col=(t+gx*0.5+gy*0.3)%30<15 and 7 or 6
        pset(gx,gy,col) pset(gx+7,gy,col)
        pset(gx,gy+7,col) pset(gx+7,gy+7,col)
      end
    end
  end
  -- active cursor cell
  local x,y=inv.px,inv.py
  local c=(t%30<20) and 7 or 6
  rectfill(x+1,y+1,x+6,y+6,1)
  rect(x,y,x+7,y+7,c)
  local s=inv.slots[inv.pslot]
  if s then
    all_colors_to(0)
    spr(s.spr,x-1,y) spr(s.spr,x+1,y)
    spr(s.spr,x,y-1) spr(s.spr,x,y+1)
    all_colors_to()
    spr(s.spr,x,y)
    po(s.n,x+4,y+4)
  end
end

-- screen-space HUD + inventory/crafting panels (call with camera())
function draw_inv_hud()
  if inv.open then
    if inv.craft_open then draw_inv_craft()
    else draw_inv_menu() end
  elseif not inv.placing then
    local tool=inv_tool()
    if tool then
      rectfill(1,1,10,10,0)
      spr(tool.spr,2,2)
      po(tool.name,13,2)
    end
  end
  if inv.placing then
    po("❎:place 🅾️:cancel",2,121)
  end
end

function draw_inv_menu()
  local sz=10
  local w=inv.cols*sz  -- 50
  local h=inv.rows*sz  -- 30
  local ox=40 local oy=32
  local x=4
  -- bg panel
  rectfill(32+x,28,95-x,63,0)
  rect(37,29,90,62,7)
  -- craft hint at top of panel (press up from row 1 to open)
  po("up:craft",52,30,5)

  for i=1,15 do
    local c=(i-1)%inv.cols
    local r=flr((i-1)/inv.cols)
    local ix=ox+c*sz local iy=oy+r*sz

    -- slot background (blue if active tool)
    local bg=0
    if i==inv.atool then bg=9 end
    rectfill(ix,iy,ix+8,iy+8,bg)

    -- swap-from slot: pulsing highlight so player knows it's selected
    if i==inv.swap_from then
      local flash=(t%20<10) and 10 or 9
      rect(ix-1,iy-1,ix+9,iy+9,flash)
    end

    -- cursor
    if i==inv.cur then
      rect(ix-1,iy-1,ix+8,iy+8,7)
    end

    -- sprite + stack count
    local s=inv.slots[i]
    if s then
      all_colors_to(0)
      spr(s.spr,ix-1,iy) spr(s.spr,ix+1,iy)
      spr(s.spr,ix,iy-1) spr(s.spr,ix,iy+1)
      all_colors_to()
      spr(s.spr,ix,iy)
      if s.n>1 then po(s.n,ix+sz-5,iy+sz-6) end
    end
  end

  -- bottom info line
  if inv.swap_from>0 then
    if inv.swap_from==inv.cur then
      po("❎again:place",38,oy+h+4,10)
    else
      po("❎:swap 🅾️:cancel",38,oy+h+4,10)
    end
  else
    local sel=inv.slots[inv.cur]
    if sel then
      local nm=sel.name
      if sel.tool then nm=nm.." (tool)" end
      po(nm,38,oy+h+4)
    end
  end
end

function draw_inv_craft()
  local x=4
  -- same panel footprint as inventory
  rectfill(32+x,28,95-x,63,0)
  rect(37,29,90,62,7)
  po("crafting",48,31)

  -- recipe rows
  for i,r in ipairs(crafts) do
    local ry=38+(i-1)*6
    local sel=i==inv.craft_sel
    if sel then rectfill(38,ry-1,89,ry+5,1) end
    local def=itms[r.out[1]]
    if def then spr(def.spr,39,ry) end
    po(r.out[1],49,ry+1,sel and 7 or 6)
    local ok=can_craft(r)
    po(ok and "ok" or "--",80,ry+1,ok and 11 or 8)
  end

  -- requirements for selected recipe shown below panel
  local sel_r=crafts[inv.craft_sel]
  if sel_r then
    local rx=38
    for _,req in ipairs(sel_r.inp) do
      po(req[2].."x"..sub(req[1],1,4),rx,64,can_craft(sel_r) and 11 or 8)
      rx+=22
    end
  end
  po("❎:make 🅾️:back",38,70,5)
end
