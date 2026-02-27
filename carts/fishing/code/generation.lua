
function gen_room(dif)
  zone = flr(diff / 3)
  if zone > 2 then
    zone = flr(rnd(3))
  end
  
  -- clear room first
  for x = 0, 47 do
    for y = 0, 47 do
      mset(x, y, 0)
    end
  end
  
  -- generate terrain
  for x = 0, 47 do
    for y = 0, 47 do
      local c = flr(rnd(7)+1)+zone*8
      mset(x, y, c)
    end
  end
  
  -- add rocks (solid tiles)
  generate_rocks()
  
  -- add chests (rare)
  generate_chests()
  
  -- add rare items stuck in rocks
  generate_rare_items()
end

function generate_rocks()
  local rock_count = flr(rnd(15)) + 5  -- 5-20 rocks per room
  for i = 1, rock_count do
    local x = flr(rnd(40)) + 4  -- avoid edges
    local y = flr(rnd(40)) + 4
    -- use tiles 32-47 for different rock types
    local rock_tile = 56 + flr(rnd(7))
    mset(x, y, rock_tile)
    fset(rock_tile, 0, true)  -- set solid flag
  end
end

function generate_chests()
  -- 10% chance for a chest per room
  if rnd() < 0.1 then
    local x = flr(rnd(40)) + 4
    local y = flr(rnd(40)) + 4
    -- make sure it's not on a rock
    if not fget(mget(x, y), 0) then
      mset(x, y, 47)  -- chest tile
      fset(47, 1, true)  -- set chest flag
    end
  end
end

function generate_rare_items()
  local item_count = flr(rnd(3)) + 1  -- 1-3 rare items per room
  for i = 1, item_count do
    local x = flr(rnd(40)) + 4
    local y = flr(rnd(40)) + 4
    -- check if adjacent to a rock
    local has_adjacent_rock = false
    for dx = -1, 1 do
      for dy = -1, 1 do
        if dx != 0 or dy != 0 then
          local adj_tile = mget(x + dx, y + dy)
          if fget(adj_tile, 0) then  -- check solid flag
            has_adjacent_rock = true
            break
          end
        end
      end
      if has_adjacent_rock then break end
    end
    
    if has_adjacent_rock and not fget(mget(x, y), 0) and not fget(mget(x, y), 1) then
      -- use tiles 49-63 for rare items
      local item_tile = 112 + flr(rnd(7))
      mset(x, y, item_tile)
      fset(item_tile, 2, true)  -- set rare item flag
    end
  end
end

-- perlin-like noise using sine waves
function noise2d(x, y)
  return (sin(x*rnd() + y*0.12) + sin(x*rnd() - y*0.15) + sin(x*rnd() + y*0.25))/30
end

-- spawn kelp field clumped into corners, snapped to 8x8 grid
function spawn_kelp_field()
  local margin = 8 -- 2 cells kept clear on every edge
  for rmx = 0, 2 do
    for rmy = 0, 2 do
      local cx = rmx * 128 + 64
      local cy = rmy * 128 + 64
      local rad = 56  -- multiple of 8
      -- iterate over inner 8x8 grid cells only (skip edge margin)
      for gx = rmx * 128 + margin, (rmx + 1) * 128 - margin - 8, 8 do
        for gy = rmy * 128 + margin, (rmy + 1) * 128 - margin - 8, 8 do
          local x = gx + 4  -- cell center
          local y = gy + 4
          -- distance to nearest corner bias
          local dx = abs(x - cx)
          local dy = abs(y - cy)
          local corner_dist = min(dx, dy)
          local corner_bias = corner_dist / rad
          local threshold = 0.15 - corner_bias * 0.15
          local n = noise2d(x, y)
          if n > threshold then
            create_kelp(x, y)
          end
        end
      end
    end
  end
end

-- function create_tiles(rmx, rmy)
--   for x = 0, 6 do
--     for y = 0, 6 do
--       create_tile(rmx - roomw * 4 + x * 8 + 4, rmy - roomw * 4 + y * 8 + 4)
--     end
--   end
-- end

-- function create_tile(x, y)
--   local ti = {
--     x = x,
--     y = y,
--     w = 8,
--     h = 8,
--     pressed = false,
--     animt = 0,
--     draw = draw_tileshine,
--     update = update_tile,
--     regs = { objs.to_update, objs.to_draw[1], objs.tiles }
--   }
--   register_to_regs(ti)
--   return ti
-- end

-- function update_tile(ti)
-- end

-- function draw_tileshine(ti)
--   if not ti.pressed then return end
--   draw_anim(ti.x, ti.y, "tile", "shine", ti.animt)
-- end