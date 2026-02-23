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
   debug = "test"
   diff = 0
   start_coroutine(nxt_ord, "nxt_ord")
   start_coroutine(create_enemies, "create_enemies")
   gen_room(roomx * roomw * 8, roomy * roomw * 8, diff)
   create_explosion(roomx, roomy, 8, 7)
   -- sfx(12)
end

t = 0
function _update60()
   update_coroutines()
   update_objects()
   update_camera()
   timer:update()
   t += 1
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

camx, camy, shkx, shky, camrx, camry = 0, 0, 0, 0, 0, 0
function _draw()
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