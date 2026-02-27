-- inventory system
-- tool sprites: draw bubble wand at spr 120, scissors at spr 121

itms = {
  gloves = { spr=120, tool=true },
  scissors    = { spr=121, tool=true },
  kelp        = { spr=105, stack=true, max_stack=10 },
  kelp_leaf = { spr=24, stack=true, max_stack=5},
  celery = { spr=25, stack=true, max_stack=5},
  cabbage = { spr=26, stack=true, max_stack=5},
  peas = { spr=27, stack=true, max_stack=5},
  plastic     = { spr=8,   stack=true, max_stack=8},
  paper       = { spr=9,   stack=true, max_stack=8 },
  cigarette   = { spr=10,  stack=true, max_stack=10 },
  can         = { spr=11,  stack=true, max_stack=10 },
}
function init_inv()
  inv = {
    open = false,
    slots = {},
    cur = 1,
    cols = 5,
    rows = 3,
    atool = 0,
    placing = false,
    px = 0, py = 0,
    pslot = 0,
    cd = 0,
  }
  for i = 1, 15 do inv.slots[i] = nil end
  inv_add("gloves")
  inv_add("scissors")
  inv.atool = 1
end

function inv_add(name, n)
  n = n or 1
  local def = itms[name]
  if not def then return false end
  
  local remaining = n
  if def.stack then
    -- try to add to existing stacks
    for i = 1, 15 do
      if remaining <= 0 then break end
      local s = inv.slots[i]
      if s and s.name == name then
        local max = def.max_stack or 99
        local space = max - s.n
        if space > 0 then
          local add_amount = min(space, remaining)
          s.n += add_amount
          remaining -= add_amount
        end
      end
    end
  end
  
  -- if items remaining, use new slots
  while remaining > 0 do
    for i = 1, 15 do
      if remaining <= 0 then break end
      if not inv.slots[i] then
        local max = def.max_stack or 99
        local add_amount = min(max, remaining)
        inv.slots[i] = {
          name = name, spr = def.spr,
          n = add_amount, tool = def.tool, stack = def.stack
        }
        remaining -= add_amount
      end
    end
    if remaining > 0 then return false end -- inventory full
  end
  
  return true
end

function inv_rem(i, n)
  n = n or 1
  local s = inv.slots[i]
  if not s then return end
  s.n -= n
  if s.n <= 0 then
    if inv.atool == i then inv.atool = 0 end
    inv.slots[i] = nil
  end
end

function inv_tool()
  return inv.atool > 0 and inv.slots[inv.atool] or nil
end

-------------------------------
-- update
-------------------------------

function upd_inv()
  inv.cd = max(0, inv.cd - 1)
  -- toggle with x+c
  if btn(4) and btn(5) and inv.cd <= 0 then
    inv.placing = false
    inv.open = not inv.open
    inv.cd = 15
    return
  end
  if inv.open then
    upd_inv_menu()
    return
  end
  if inv.placing then
    upd_inv_place()
    return
  end
  upd_inv_tool()
end

function upd_inv_menu()
  if btnp(0) then inv.cur -= 1 end
  if btnp(1) then inv.cur += 1 end
  if btnp(2) then inv.cur -= inv.cols end
  if btnp(3) then inv.cur += inv.cols end
  inv.cur = mid(1, inv.cur, 15)

  if btnp(5) and not btn(4) then
    local s = inv.slots[inv.cur]
    if s then
      if s.tool then
        -- equip as active tool
        inv.atool = inv.cur
        inv.open = false
        sfx(6)
      else
        -- enter placement mode
        inv.placing = true
        inv.pslot = inv.cur
        inv.open = false
        inv.px = flr(pl.x / 8) * 8
        inv.py = flr(pl.y / 8) * 8
      end
    end
  end

  if btnp(4) and not btn(5) then
    inv.open = false
  end
end

function upd_inv_place()
  local ndx, ndy = 0, 0
  if btnp(0) then ndx = -8 end
  if btnp(1) then ndx = 8 end
  if btnp(2) then ndy = -8 end
  if btnp(3) then ndy = 8 end
  
  -- try new position
  local nx, ny = inv.px + ndx, inv.py + ndy
  -- snap to 8x8 grid
  nx = flr(nx / 8) * 8
  ny = flr(ny / 8) * 8
  
  -- check if within circular radius (24px = 3 cells)
  local dx = nx + 4 - pl.x  -- cell center
  local dy = ny + 4 - pl.y
  local d_sq = dx*dx + dy*dy
  if d_sq <= 576 then  -- 24px radius
    inv.px = nx
    inv.py = ny
  end

  if btnp(5) then
    local s = inv.slots[inv.pslot]
    if s then
      -- check if item already exists at this grid position
      if not item_at_grid(inv.px + 4, inv.py + 4) then
        inv_place(s.name, inv.px + 4, inv.py + 4)
        inv_rem(inv.pslot)
        sfx(6)
      else
        sfx(10)  -- error sound when position occupied
      end
    end
    if (s.n < 1) inv.placing = false
  end
  if btnp(4) then
    inv.placing = false
  end
end

-- find inventory slot with matching item name
function find_inv_item(name)
  for i = 1, 15 do
    local s = inv.slots[i]
    if s and s.name == name then
      return i
    end
  end
  return nil
end

-- check if any item exists at grid position (8x8 grid)
function item_at_grid(gx, gy)
  local grid_x = flr(gx / 8) * 8
  local grid_y = flr(gy / 8) * 8
  for ingr in all(get_objs_in_room("ingr", rx, ry)) do
    local ingr_grid_x = flr(ingr.x / 8) * 8
    local ingr_grid_y = flr(ingr.y / 8) * 8
    if ingr_grid_x == grid_x and ingr_grid_y == grid_y then
      return true
    end
  end
  return false
end

function inv_place(name, x, y)
  if name == "kelp" then
    create_kelp(x, y)
  else
    spawn_ingr(x, y, name, 0)
  end
end

-- find nearest ingr within radius using quadrant filtering:
-- cardinal facing checks one axis → 2 quadrants
-- diagonal facing checks both axes → 1 quadrant
-- filter: optional function(ingr)->bool
function find_tool_target(filter)
  local best, bd = nil, 20  -- max reach
  for ingr in all(get_objs_in_room("ingr", rx, ry)) do
    local dx = ingr.x - pl.x
    local dy = ingr.y - pl.y
    local d = sqrt(dx*dx + dy*dy)
    if d < bd then
      local ok = true
      -- for each non-zero face axis, target must be on same side
      if abs(pl.facedx) > 0.1 then
        ok = ok and (dx * pl.facedx > 0)
      end
      if abs(pl.facedy) > 0.1 then
        ok = ok and (dy * pl.facedy > 0)
      end
      if ok and (not filter or filter(ingr)) then
        best, bd = ingr, d
      end
    end
  end
  return best
end

function upd_inv_tool()
  if not btnp(5) or btn(4) then return end
  local tool = inv_tool()
  if not tool then return end

  if tool.name == "gloves" then
    local hit = find_tool_target(function(i) return i.flr and not i.flw end)
    if hit then
      local iname = hit.name
      if inv_add(iname) then
        create_bubble(hit.x, hit.y, 3)
        if hit.flw then
          del(pl.ingr, hit)
          del(pl.ingr_nam, hit.name)
        end
        delete_registered(hit)
        sfx(6)
      end
    end

  elseif tool.name == "scissors" then
    local hit = find_tool_target(function(i) return i.name == "kelp" and i.flr end)
    if hit then
      hit.eat(hit)
      spawn_ingr(hit.x, hit.y, "kelp_leaf", 0)
      create_smoke(hit.x, hit.y, 2)
      sfx(7)
    end
  end
  
  -- check for tile interactions
  check_tile_interaction(tool)
end

function check_tile_interaction(tool)
  -- check tile in front of player
  local check_x = pl.x + pl.facedx * 12
  local check_y = pl.y + pl.facedy * 12
  
  local tile_type = get_tile_type(check_x, check_y)
  
  if tile_type == "chest" then
    -- open chest
    local tx = flr(check_x / 8)
    local ty = flr(check_y / 8)
    mset(tx, ty, 0)  -- remove chest tile
    
    -- give random reward
    local rewards = {"kelp", "food", "plastic", "paper", "cigarette", "can"}
    local reward = rnd(rewards)
    if inv_add(reward) then
      create_bubble(check_x, check_y, 5)
      sfx(8)  -- chest open sound
    end
    
  elseif tile_type == "rare_item" then
    -- collect rare item
    local tx = flr(check_x / 8)
    local ty = flr(check_y / 8)
    local tile = mget(tx, ty)
    mset(tx, ty, 0)  -- remove item tile
    
    -- determine what rare item it is based on tile
    local rare_items = {"kelp_leaf", "celery", "cabbage", "peas"}
    local item_index = (tile - 112) % #rare_items + 1
    local item_name = rare_items[item_index]
    
    if inv_add(item_name) then
      create_bubble(check_x, check_y, 4)
      sfx(9)  -- rare item collect sound
    end
  end
end

-------------------------------
-- draw
-------------------------------

-- held tool floating above player (world camera)
function draw_held_tool()
  if not pl then return end
  local tool = inv_tool()
  if not tool then return end
  local tx = pl.faceleft and pl.x+2 or pl.x - 9 
  local ty = pl.y - 8 + sin(t * 0.02) * 1.5
  -- draw outline
  all_colors_to(0)
  spr(tool.spr, tx-1, ty ,1,1,pl.faceleft)
  spr(tool.spr, tx+1, ty, 1,1,pl.faceleft)
  spr(tool.spr, tx, ty-1,1,1, pl.faceleft)
  spr(tool.spr, tx, ty+1,1,1, pl.faceleft)
  all_colors_to()
  -- draw sprite
  spr(tool.spr, tx, ty,1,1, pl.faceleft)
  -- show rect locked to nearest valid target in facing direction
  local filter
  if tool.name == "gloves" then
    filter = function(i) return i.flr and not i.flw end
  elseif tool.name == "scissors" then
    filter = function(i) return i.name == "kelp" and i.flr end
  end
  if filter then
    local hit = find_tool_target(filter)
    if hit then
      rect(hit.x - 4, hit.y - 4, hit.x + 3, hit.y + 3, rnd(split'0,7,6,12,14,15'))
    end
  end
  
  -- show interaction hint for tiles
  show_tile_interaction_hint(tool)
end

function show_tile_interaction_hint(tool)
  -- check tile in front of player
  local check_x = pl.x + pl.facedx * 12
  local check_y = pl.y + pl.facedy * 12
  
  local tile_type = get_tile_type(check_x, check_y)
  
  if tile_type == "chest" then
    -- highlight chest
    local tx = flr(check_x / 8) * 8
    local ty = flr(check_y / 8) * 8
    rect(tx, ty, tx + 7, ty + 7, 10)  -- yellow highlight for chest
  elseif tile_type == "rare_item" then
    -- highlight rare item
    local tx = flr(check_x / 8) * 8
    local ty = flr(check_y / 8) * 8
    rect(tx, ty, tx + 7, ty + 7, 11)  -- cyan highlight for rare item
  end
end

function draw_place_cursor()
  -- circle grid placement: 24px radius (3 cells)
  local cx, cy = flr(pl.x / 8) * 8, flr(pl.y / 8) * 8
  
  -- draw grid cells within circular radius
  for gx = cx - 24, cx + 24, 8 do
    for gy = cy - 24, cy + 24, 8 do
      local dx = gx + 4 - pl.x
      local dy = gy + 4 - pl.y
      local d_sq = dx*dx + dy*dy
      if d_sq <= 576 then  -- within 24px radius
        -- draw subtle dots at corners
        local col = (t + gx * 0.5 + gy * 0.3) % 30 < 15 and 7 or 6
        pset(gx,     gy,     col)
        pset(gx + 7, gy,     col)
        pset(gx,     gy + 7, col)
        pset(gx + 7, gy + 7, col)
      end
    end
  end
  
  -- active cursor cell
  local x, y = inv.px, inv.py
  local c = (t % 30 < 20) and 7 or 6
  rectfill(x + 1, y + 1, x + 6, y + 6, 1)
  rect(x, y, x + 7, y + 7, c)
  local s = inv.slots[inv.pslot]
  if s then
    -- draw outline
    all_colors_to(0)
    spr(s.spr, x-1, y)
    spr(s.spr, x+1, y)
    spr(s.spr, x, y-1)
    spr(s.spr, x, y+1)
    all_colors_to()
    -- draw sprite
    spr(s.spr, x, y)
    po(s.n, x + 4, y + 4)
  end
end

-- screen-space hud + inventory menu (call with camera())
function draw_inv_hud()
  -- active tool icon in corner
  if inv.open then
    draw_inv_menu()
  elseif not inv.placing then
    local tool = inv_tool()
    if tool then
      rectfill(1, 1, 10, 10, 0)
      spr(tool.spr, 2, 2)
      po(tool.name, 13, 2)
    end
  end
  if inv.placing then
    po("❎:place 🅾️:cancel", 2, 121)
  end
end

function draw_inv_menu()
  local sz = 10
  local w = inv.cols * sz  -- 56
  local h = inv.rows * sz  -- 42
  -- center panel: total panel size is (w+6) x (h+20)
  local ox = 40
  local oy = 32
  -- bg panel
  local x = 4
  rectfill(32 +x,28, 95 -x, 63, 0)
  rect(37,29, 90, 62, 7)

  for i = 1, 15 do
    local c = (i - 1) % inv.cols
    local r = flr((i - 1) / inv.cols)
    local x = ox + c * sz
    local y = oy + r * sz

    -- cell
    local bg = 0
    if i == inv.atool then bg = 9 end
    rectfill(x, y, x + 8 , y + 8 , bg)

    -- cursor highlight
    if i == inv.cur then
      rect(x - 1, y - 1, x + 8 , y + 8 , 7)
    end

    -- item sprite + count
    local s = inv.slots[i]
    if s then
      -- draw outline
      all_colors_to(0)
      spr(s.spr, x-1, y)
      spr(s.spr, x+1, y)
      spr(s.spr, x, y-1)
      spr(s.spr, x, y+1)
      all_colors_to()
      -- draw sprite
      spr(s.spr, x, y)
      if s.n > 1 then
        po(s.n, x + sz - 5, y + sz - 6)
      end
    end
  end

  -- selected item name
  local sel = inv.slots[inv.cur]
  if sel then
    local nm = sel.name
    if sel.tool then nm = nm .. " *" end
    po(nm, 38, oy + h + 4)
  end
end
