
function gen_room(dif)
  zone = flr(diff / 3)
  if zone > 2 then
    zone = flr(rnd(3))
  end
  for x = 0, 47 do
    for y = 0, 47 do
      local c = flr(rnd(7)+1)+zone*8
      mset(x, y, c)
    end
  end
end

-- perlin-like noise using sine waves
function noise2d(x, y)
  return (sin(x*rnd() + y*0.12) + sin(x*rnd() - y*0.15) + sin(x*rnd() + y*0.25))/30
end

-- spawn kelp field clumped into corners
function spawn_kelp_field()
  local step = 10
  for rx = 0, 2 do
    for ry = 0, 2 do
      local cx = rx * 128 + 64
      local cy = ry * 128 + 64
      local rad = 55
      for x = cx - rad, cx + rad, step do
        for y = cy - rad, cy + rad, step do
          -- distance to nearest corner bias
          local dx = abs(x - cx)
          local dy = abs(y - cy)
          local corner_dist = min(dx, dy)
          local corner_bias = corner_dist / (rad)
          local threshold = 0.1 - corner_bias * 0.1
          
          local n = noise2d(x, y)
          if n > threshold then
            create_kelp(x, y )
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