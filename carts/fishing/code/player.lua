butarr = split "1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1"
dirx = split "0,-0.15,0.15,0,0,-0.0975,0.0975,0.0975,-0.0975"
diry = split "0,0,0,-0.15,0.15,-0.0975,-0.0975,0.0975,0.0975"
dirnx = split "0,-1,1,0,0,-0.707,0.707,0.707,-0.707"
dirny = split "0,0,0,-1,1,-0.707,-0.707,0.707,0.707"
lastdir = 1
pl_x, pl_y = 0, 0
function create_pl(x, y)
   local pl = create_obj(x, y)
   pl.cm, pl.ingr, pl.name = true, {}, "pl"
   pl.state, pl.faceleft, pl.facedx, pl.facedy, pl_x, pl_y, pl.x, pl.y = "idle", true, 1, 0, x, y, x, y
   pl.update = update_pl
   pl.regs = { objs.to_update, objs.to_draw[2] }
   register_to_regs(pl)
   return pl
end

function update_pl(pl)
   pl.animt += 0.01
   pl.x, pl.y = pl_x, pl_y
   if (game_state == "transition") return
   if (inv.open) return
   if inv.placing then
      -- grid-based movement while placing
      if not pl.grid_snapped then
         pl_x = flr(pl_x / 8) * 8 + 4 pl_y = flr(pl_y / 8) * 8 + 4
         pl.vx, pl.vy = 0, 0
         pl.grid_snapped = true
      end
      local gdx, gdy = 0, 0
      if (btnp '0') gdx = -1 
      if (btnp '1') gdx = 1 
      if (btnp '2') gdy = -1 
      if (btnp '3') gdy = 1 
      if gdx != 0 or gdy != 0 then
         pl.facedx, pl.facedy = gdx, gdy
         if (gdx != 0) pl.faceleft = gdx > 0 
         local nx, ny = pl_x + gdx * 8, pl_y + gdy * 8
         local ox, oy = pl_x, pl_y
         pl_x = nx 
         if (cmap(pl)) pl_x = ox 
         pl_y = ny 
         if (cmap(pl)) pl_y = oy
      end
      pl.state = "idle"
   else
      pl.grid_snapped = false

      local dir = butarr[1 + (btn() & 0b1111)]
      if lastdir != dir and dir >= 5 then
         pl_x = flr(pl_x) + 0.5 pl_y = flr(pl_y) + 0.5
      end
      local dx, dy = dirx[dir], diry[dir]
      pl.vx += dx pl.vy += dy
      lastdir = dir

      if (dir != 1) pl.facedx = dirnx[dir] pl.facedy = dirny[dir]

      local ox = pl_x pl_x += pl.vx
      if cmap(pl) then
         pl_x = ox pl.vx = 0
      end
      local oy = pl_y pl_y += pl.vy
      if cmap(pl) then
         pl_y = oy pl.vy = 0
      end

      local ns = (abs(pl.vx) > 0.1 or abs(pl.vy) > 0.1) and "run" or "idle"
      if ns != pl.state then
         pl.state = ns pl.animt = 0
      end
      if (pl.vx != 0) pl.faceleft = pl.vx > 0 
      pl.vx *= .87 pl.vy *= .87
   end

   local rx128 = rx * 128
   local ry128 = ry * 128
   local nx, ny = rx, ry
   if pl_x < rx128 then
      if rx > 0 then nx = rx - 1 else pl_x = rx128 end
   elseif pl_x > rx128 + 128 then
      if rx < WORLD_CHUNKS_X - 1 then nx = rx + 1 else pl_x = rx128 + 128 end
   end
   if pl_y < ry128 then
      if ry > 0 then ny = ry - 1 else pl_y = ry128 end
   elseif pl_y > ry128 + 128 then
      if ry < WORLD_CHUNKS_Y - 1 then ny = ry + 1 else pl_y = ry128 + 128 end
   end
   if (nx != rx or ny != ry) then start_transition(nx, ny) end
   if (rnd'1'< 0.02) create_bubble(pl_x+rndrange(1), pl_y)
end