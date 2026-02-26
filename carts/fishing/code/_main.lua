objs = {
   to_update = {},
   to_draw = {},
   ingr = {},
   tiles = {},
   en = {}
}

for i = 0, 4 do
   objs.to_draw[i] = {}
end

col_drk = split '1, 1, 1, 1, 2, 1, 5, 6, 2, 4, 9, 3, 1, 1, 8, 9'

roomw = 16

firstinit = true
function _init()
   if firstinit then
      --  music(0, 0, 4)
   end

   for i = 0, 100 do
      cls(0)
      spr(169, 10, 80, 2, 2)
      po("spilledspaghet\n@mielsmiels", 10, 98, 0, 9)
      flip()
      if (btn() != 0) break
   end
   poke(0x5f5f, 0x10)
   memset(0x5f70, 0xff, 16)
   fade(-100,0,30)

   shake, t, freeze, selectedoption = 0, 0, 0, 0
   coroutines = {}
   objs.to_update = {}
   for i = 0, 4 do
      objs.to_draw[i] = {}
   end
   objs.ingr = {}
   objs.tiles = {}
   objs.en = {}
   orders = {}
   rx = 1
   ry = 1
   roomx = rx * 128 + 64
   roomy = ry * 128 + 64
   frx = 0.87

   pl = create_pl(roomx, roomy)
   debug = "-"
   diff = 0
   game_state = "playing"
   start_coroutine(nxt_ord, "nxt_ord")
   create_fish(64,64)
   spawn_kelp_field()
   gen_room(diff)
   -- sfx(12)
end

-- always runs regardless of game state
function update_persistent()
   update_coroutines()
   update_objects()
   update_camera()
   timer:update()
   t += 1
end

-- state: playing
function update_playing()
   if not pl then
      game_state = "game_over"
      return
   end
   if freeze > 0.1 then
      freeze -= 1
      return
   end
   -- stagger ingr-vs-ingr collision: check a few per frame
   local ingrs = get_objs_in_room("ingr", rx, ry)
   local n = #ingrs
   if n > 1 then
      local start = t % n + 1
      for i = start, min(start + 2, n) do
         local en = ingrs[i]
         if en then
            local col = collide_objgroup(en, "ingr")
            if col then
               local a = atan2(col.x - en.x, col.y - en.y)
               en.vx -= cos(a) * 0.2
               en.vy -= sin(a) * 0.2
            end
         end
      end
   end
end

-- state: shop
function update_shop()
   -- shop logic here
end

-- state: game_over
function update_game_over()
   if btnp(5) then
      _init()
   end
end

-- state: transition
function update_transition()
   local target_camx = roomx - 64
   local target_camy = roomy - 64 - 4
   
   -- move player slightly into the new room
   if pl.x < rx * 128 + 8 then pl.x += 1 end
   if pl.x > (rx + 1) * 128 - 8 then pl.x -= 1 end
   if pl.y < ry * 128 + 8 then pl.y += 1 end
   if pl.y > (ry + 1) * 128 - 8 then pl.y -= 1 end
   
   if abs(camx - target_camx) < 1 and abs(camy - target_camy) < 1 then
      camx = target_camx
      camy = target_camy
      game_state = "playing"
   end
end

function start_transition(next_rx, next_ry)
   rx = next_rx
   ry = next_ry
   roomx = rx * 128 + 64
   roomy = ry * 128 + 64
   game_state = "transition"
end

t = 0
function _update60()
   update_persistent()
   if     game_state == "playing"   then update_playing()
   elseif game_state == "transition" then update_transition()
   elseif game_state == "shop"      then update_shop()
   elseif game_state == "game_over" then update_game_over()
   end
end

camx, camy, shkx, shky, camrx, camry = 0, 0, 0, 0, 0, 0

-- state draws
function draw_playing()
   cls(0)
   xmod = camx + shkx
   ymod = camy + shky
   camera(xmod, ymod)
   draw_room(roomx, roomy)

   local cx = flr(xmod / 16) * 16
   local cy = flr(ymod / 16) * 16
   for y = 0, 18, 2 do
      for x = 0, 18, 2 do
         local wx = cx + x * 8
         local wy = cy + y * 8
         p = sin((time() - wx * 0.01 - wy * 0.02) * 0.2)
         if (p < 1) fillp(░) if (p < 0.8) fillp(ˇ) if (p > 0.5) rectfill(wx, wy, wx + 15, wy + 15, 6)
      end
   end
   fillp()
   draw_objects()
   draw_gui()
   print(debug, 0, 0, 7)
end

function draw_shop()
   cls(0)
   camera()
   -- shop draw here
end

function draw_game_over()
   cls(0)
   camera()
   po("game over", 64, 64 - 16)
   local txt
   if diff > 12 then
      txt = "you were looping, you beat the game!" .. flr((diff - 12) * 4)
   else
      txt = "you got to " .. flr(diff / 3) .. " - " .. flr(diff) % 3 .. "/3 - " .. flr(diff * 4) % 4 .. "/4" .. "!"
   end
   po(txt, 64, 64 + 4 * cos(t))
   if t % 0.2 < 0.15 then
      po("press ❎ to try again", 64, 64 + 15)
   end
end

function _draw()
   if     game_state == "playing"   then draw_playing()
   elseif game_state == "transition" then draw_playing()
   elseif game_state == "shop"      then draw_shop()
   elseif game_state == "game_over" then draw_game_over()
   end
   if _pf > 0 then
      if _pf == 1 then
         _pi = _pe
      else
         _pi += (_pe - _pi) / _pf
      end
      _pf -= 1
   end
   local pix = 6 + flr(_pi / 20 + 0.5)
   if pix != 6 then
      for x = 0, 15 do
      pal(x, _shex[sub(_pl[x], pix, pix)], 2)
      end
   else
      pal()
   end
end


_shex = {
   ["0"] = 0, ["1"] = 1,
   ["2"] = 2, ["3"] = 3, ["4"] = 4, ["5"] = 5,
   ["6"] = 6, ["7"] = 7, ["8"] = 8, ["9"] = 9,
   ["a"] = 10, ["b"] = 11, ["c"] = 12,
   ["d"] = 13, ["e"] = 14, ["f"] = 15
}
_pl = {
   [0] = "00000015d67",
   [1] = "0000015d677",
   [2] = "00249a77777",
   [3] = "0000249a777",
   [4] = "0000249a777",
   [5] = "000015d6777",
   [6] = "0015d677777",
   [7] = "015d6777777",
   [8] = "000028ef777",
   [9] = "000249a7777",
   [10] = "00249a77777",
   [11] = "00013b77777",
   [12] = "00013c77777",
   [13] = "00015d67777",
   [14] = "00024ef7777",
   [15] = "0024ef77777"
}
_pi,_pe,_pf = 0,0,0

function fade(from, to, f)
   _pi,_pe,_pf  = from,to,f
end