butarr = split "1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1"
dirx = split "0,-1,1,0,0,-1,1,1,-1"
diry = split "0,0,0,-1,1,-1,-1,1,1"
lastdir = 1
pl_x, pl_y = 0, 0
function create_pl(x, y)
   local pl = create_obj(x, y)
   local gx, gy = flr(x / 8) * 8 + 4, flr(y / 8) * 8 + 4
   pl.cm, pl.ingr, pl.name = true, {}, "pl"
   pl.state, pl.faceleft, pl.facedx, pl.facedy, pl_x, pl_y, pl.x, pl.y = "idle", true, 1, 0, gx, gy, gx, gy
   pl.move_from_x, pl.move_from_y = gx, gy
   pl.move_to_x, pl.move_to_y = gx, gy
   pl.move_t, pl.move_dur = 1, 6
   pl.moving = false
   pl.update = update_pl
   pl.regs = { objs.to_update, objs.to_draw[2] }
   register_to_regs(pl)
   return pl
end
function update_pl(pl)
   pl.animt += 0.01
   pl.x, pl.y = pl_x, pl_y
   
   local dir = butarr[1 + (btn() & 15)]
   local dx, dy = dirx[dir], diry[dir]

   local function pl_cmap_at(x, y)
      local ox, oy = pl.x, pl.y
      pl.x, pl.y = x, y
      local hit = cmap(pl)
      pl.x, pl.y = ox, oy
      return hit
   end

   if game_state == "transition" or inv.open then return end

   -- Smooth grid movement logic
   if pl.moving then
      pl.move_t += 0.75
      local t = pl.move_t / pl.move_dur
      pl_x = pl.move_from_x + (pl.move_to_x - pl.move_from_x) * t
      pl_y = pl.move_from_y + (pl.move_to_y - pl.move_from_y) * t
      
      if t >= 1 then
         pl.moving = false
         pl_x, pl_y = pl.move_to_x, pl.move_to_y
      end
   elseif dx != 0 or dy != 0 then
      pl.facedx, pl.facedy = dx, dy
      if (dx != 0) pl.faceleft = dx > 0

      local tx, ty = pl_x + dx * 8, pl_y + dy * 8
      if not pl_cmap_at(tx, ty) then
         pl.move_from_x, pl.move_from_y = pl_x, pl_y
         pl.move_to_x, pl.move_to_y = tx, ty
         pl.move_t = 0
         pl.moving = true
      end
   end

   -- Update animation state
   local ns = pl.moving and "run" or "idle"
   if ns != pl.state then
      pl.state = ns
   end

   -- Screen Boundaries & Chunk Transitions 
   local rx128, ry128 = rx * 128, ry * 128
   local nx, ny = rx, ry
   
   if pl_x < rx128 then nx = rx - 1 elseif pl_x > rx128 + 128 then nx = rx + 1 end
   if pl_y < ry128 then ny = ry - 1 elseif pl_y > ry128 + 128 then ny = ry + 1 end
   
   -- Clamp player to world bounds
   if nx < 0 or nx >= WORLD_CHUNKS_X then pl_x, nx = mid(rx128, pl_x, rx128 + 128), rx end
   if ny < 0 or ny >= WORLD_CHUNKS_Y then pl_y, ny = mid(ry128, pl_y, ry128 + 128), ry end

   if (nx != rx or ny != ry) start_transition(nx, ny)
   
   pl.x, pl.y = pl_x, pl_y
   if (rnd(1) < 0.02) create_bubble(pl_x + rndrange(1), pl_y)
end