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
rx, ry, roomx, roomy = 0, 0, 0, 0
roomw = 16
world_size = 3
world_min_idx = 0
world_max_idx = 2
menu_idx = 1
size_idx = 1
has_save = false
has_map_save = false
saved_world_size = 3
pending_world_size = 3
pending_load = false

menu_opts = { "new game", "load game" }
size_opts = { "small", "medium", "large" }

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
   init_save_data()
   shake, t = 0, 0
   menu_idx = 1
   size_idx = 1
   game_state = "menu"
   fade()
end

function init_save_data()
   cartdata("fishing_save")
   has_map_save = dget(2) == 1
   has_save = dget(0) == 1 and has_map_save
   saved_world_size = flr(dget(1))
   if saved_world_size < 1 or saved_world_size > 3 then
      saved_world_size = 3
   end
end

function save_game_meta()
   dset(0, 1)
   dset(1, world_size)
    dset(2, 1)
   has_save = true
   has_map_save = true
   saved_world_size = world_size
end

function init_game(ws, is_load)
   world_size = ws or 3
   world_min_idx = 0
   world_max_idx = world_size - 1

   if timer and timer.reset then timer:reset() end
   coroutines = {}
   objs.to_update = {}
   for i = 0, 4 do
      objs.to_draw[i] = {}
   end
   objs.ingr = {}
   objs.tiles = {}
   objs.en = {}
   rooms = {}
   orders = {}

   rx = flr(world_size / 2)
   ry = flr(world_size / 2)
   roomx = rx * 128 + 64
   roomy = ry * 128 + 64

   camx = roomx - 64
   camy = roomy - 68
   shkx, shky, camrx, camry = 0, 0, 0, 0

   pl = create_pl(roomx, roomy)
   init_inv()
   debug = "-"
   if is_load and has_map_save then
      load_generated_map()
   else
      gen_room()
      save_generated_map()
      save_game_meta()
   end
   game_state = "playing"
end

function start_game_transition(ws, is_load)
   pending_world_size = ws or 3
   pending_load = is_load and true or false
   game_state = "menu_fadeout"
   fade(0, -100, 30)
   timer:start(30, function()
      init_game(pending_world_size, pending_load)
      fade()
   end)
end

-- always runs regardless of game state
function update_persistent()
   update_coroutines()
   update_objects()
   update_camera()
   timer:update()
end

function update_menu()
   if not has_save and menu_idx == 2 then menu_idx = 1 end

   if btnp(2) then
      menu_idx -= 1
      if menu_idx < 1 then menu_idx = 2 end
      if not has_save and menu_idx == 2 then menu_idx = 1 end
   end
   if btnp(3) then
      menu_idx += 1
      if menu_idx > 2 then menu_idx = 1 end
      if not has_save and menu_idx == 2 then menu_idx = 1 end
   end

   if btnp(5) then
      if menu_idx == 1 then
         game_state = "menu_size"
      elseif menu_idx == 2 and has_save then
         start_game_transition(saved_world_size, true)
      end
   end
end

function update_menu_size()
   if btnp(2) then
      size_idx -= 1
      if size_idx < 1 then size_idx = 3 end
   end
   if btnp(3) then
      size_idx += 1
      if size_idx > 3 then size_idx = 1 end
   end
   if btnp(4) then
      game_state = "menu"
   end
   if btnp(5) then
      start_game_transition(size_idx, false)
   end
end

-- state: playing
function update_playing()
   if inv then upd_inv() end
   t += 1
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
   -- if pl.x < rx * 128 + 8 then pl.x += 1 end
   -- if pl.x > (rx + 1) * 128 - 8 then pl.x -= 1 end
   -- if pl.y < ry * 128 + 8 then pl.y += 1 end
   -- if pl.y > (ry + 1) * 128 - 8 then pl.y -= 1 end
   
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

function _update60()
   update_persistent()
   if     game_state == "menu"      then update_menu()
   elseif game_state == "menu_size" then update_menu_size()
   elseif game_state == "menu_fadeout" then
   elseif game_state == "playing"   then update_playing()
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
      for x = 0, 18, 1 do
         local wx = cx + x * 8
         local wy = cy + y * 8
         p = sin((time() - wx * 0.01 - wy * 0.02) * 0.2)
         if (p < 0.8) fillp(ˇ) if (p > 0.5) rectfill(wx, wy, wx + 15, wy + 15, 6)
      end
   end
   fillp()
   draw_objects()
   draw_gui()
   camera()
   if inv then draw_inv_hud() end
   po(game_state, rx + 64, ry + 120)
end

   function draw_title()
      cls(0)
      camera()
      spr(169, 46, 20, 2, 2)
      po("spilledspaghet", 30, 52, 7)
   end

   function draw_menu()
      draw_title()

      for i = 1, 2 do
         local y = 74 + (i - 1) * 10
         local disabled = (i == 2 and not has_save)
         local col = disabled and 5 or 7
         if i == menu_idx and not disabled then
            rect(24, y - 1, 103, y + 7, 7)
            rectfill(25, y, 102, y + 6, 1)
            col = 10
         end
         print(menu_opts[i], 32, y, col)
      end
      print("❎ select", 8, 116, 6)
   end

   function draw_menu_size()
      draw_title()
      print("new game", 44, 66, 7)

      for i = 1, 3 do
         local y = 78 + (i - 1) * 9
         local col = 7
         if i == size_idx then
            rect(34, y - 1, 93, y + 7, 7)
            rectfill(35, y, 92, y + 6, 1)
            col = 10
         end
         print(size_opts[i], 42, y, col)
      end
      print("🅾️ back  ❎ start", 12, 116, 6)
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
end

function _draw()
   if     game_state == "menu" or game_state == "menu_fadeout" then draw_menu()
   elseif game_state == "menu_size" then draw_menu_size()
   elseif game_state == "playing" or game_state == "transition" then draw_playing()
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
   _pi,_pe,_pf  = from or -100,to or 0,f or 30
end