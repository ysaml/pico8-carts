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

roomw = 15

firstinit = true
function _init()
   if firstinit then
      --  music(0, 0, 4)
      init_spawn_table()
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
   roomx = 64
   roomy = roomx
   frx = 0.87

   pl = create_pl(roomx, roomy)
   debug = "-"
   diff = 0
   game_state = "playing"
   start_coroutine(nxt_ord, "nxt_ord")
   start_coroutine(create_enemies, "create_enemies")
   create_kelp(64, 64)
   gen_room(roomx * roomw * 8, roomy * roomw * 8, diff)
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
   for en in group("ingr") do
      local col = collide_objgroup(en, "ingr")
      if col then
         local a = atan2(col.x - en.x, col.y - en.y)
         en.vx -= cos(a) * 0.2
         en.vy -= sin(a) * 0.2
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

t = 0
function _update60()
   update_persistent()
   if     game_state == "playing"   then update_playing()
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
   for y = 0, 16 do
      for x = 0, 16 do
         p = sin((time() - x * 0.1 - y * 0.2) * 0.2)
         if (p < 1) fillp(░) if (p < 0.8) fillp(ˇ) if (p > 0.5) rectfill(x * 8, y * 8, (x + 1) * 8 - 1, (y + 1) * 8 - 1, 13)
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
   elseif game_state == "shop"      then draw_shop()
   elseif game_state == "game_over" then draw_game_over()
   end
end