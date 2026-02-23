
function gen_room(rmx, rmy, dif)
  local mx = flr(rmx / 8 - roomw * 0.5) % 32
  local my = flr(rmy / 8 - roomw * 0.5) % 32

  zone = flr(diff / 3)
  if zone > 2 then
    zone = flr(rnd(3))
  end
  for x = 8,23 do
    for y = 8,23 do
      local c = flr(rnd(7)+1)+zone*8
      mset((mx + x) % 32, (my + y) % 32, c)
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