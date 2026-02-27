
MAP_SAVE_FILE = "@fishing_map.p8d"

function save_generated_map()
  cstore(0x2000, 0x2000, 0x1000, MAP_SAVE_FILE)
  cstore(0x1000, 0x1000, 0x0800, MAP_SAVE_FILE)
end

function load_generated_map()
  reload(0x2000, 0x2000, 0x1000, MAP_SAVE_FILE)
  reload(0x1000, 0x1000, 0x0800, MAP_SAVE_FILE)
end

function gen_room()
  zone = rnd'2'
  if zone > 2 then
    zone = flr(rnd'3')
  end
  
  
  -- generate terrain
  for x = 0, 47 do
    for y = 0, 47 do
      local c = flr(rnd'3'+64)+zone*4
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
  local rock_count = flr(rnd'15') + 5  -- 5-20 rocks per room
  for i = 1, rock_count do
    local x = flr(rnd'40') + 4  -- avoid edges
    local y = flr(rnd'40') + 4
    -- use tiles 32-47 for different rock types
    local rock_tile = 56 + flr(rnd'3') +zone*4
    mset(x, y, rock_tile)
  end
end

function generate_chests()
  -- 10% chance for a chest per room
  if rnd() < 0.1 then
    local x = flr(rnd'40') + 4
    local y = flr(rnd'40') + 4
    -- make sure it's not on a rock
    if not fget(mget(x, y), 0) then
      mset(x, y, 47)  -- chest tile
    end
  end
end

function generate_rare_items()
  local item_count = flr(rnd'3') + 1  -- 1-3 rare items per room
  for i = 1, item_count do
    local x = flr(rnd'40') + 4
    local y = flr(rnd'40') + 4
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
      local item_tile = 112 + flr(rnd'7')
      mset(x, y, item_tile)
    end
  end
end

-- perlin-like noise using sine waves
function noise2d(x, y)
  return (sin(x*rnd() + y*0.12) + sin(x*rnd() - y*0.15) + sin(x*rnd() + y*0.25))/30
end

-- spawn kelp field clumped into corners, snapped to 8x8 grid
-- function spawn_kelp_field()
--   local margin = 8 -- 2 cells kept clear on every edge
--   for rmx = 0, 2 do
--     for rmy = 0, 2 do
--       local cx = rmx * 128 + 64
--       local cy = rmy * 128 + 64
--       local rad = 56  -- multiple of 8
--       -- iterate over inner 8x8 grid cells only (skip edge margin)
--       for gx = rmx * 128 + margin, (rmx + 1) * 128 - margin - 8, 8 do
--         for gy = rmy * 128 + margin, (rmy + 1) * 128 - margin - 8, 8 do
--           local x = gx + 4  -- cell center
--           local y = gy + 4
--           -- distance to nearest corner bias
--           local dx = abs(x - cx)
--           local dy = abs(y - cy)
--           local corner_dist = min(dx, dy)
--           local corner_bias = corner_dist / rad
--           local threshold = 0.15 - corner_bias * 0.15
--           local n = noise2d(x, y)
--           if n > threshold then
--             create_kelp(x, y)
--           end
--         end
--       end
--     end
--   end
-- end