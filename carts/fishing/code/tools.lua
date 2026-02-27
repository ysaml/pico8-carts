function dist(x1, y1, x2, y2)
   local dx, dy = x2 - x1, y2 - y1
   return sqrt(dx * dx + dy * dy)
end

function dist_sq(x1, y1, x2, y2)
   local dx, dy = x2 - x1, y2 - y1
   return dx * dx + dy * dy
end

function collide_objgroup(obj, group)
   for obj2 in all(objs[group]) do
      if obj2 ~= obj then
         local bl = collide_objobj(obj, obj2)
         if bl then
            return obj2
         end
      end
   end

   return false
end
function unpack_split(...)
   return unpack(split(...))
 end

function split2d(s)
   local arr = split(s, "|", false)
   for k, v in pairs(arr) do
      arr[k] = split(v)
   end
   return arr
end
function collide_objobj(obj1, obj2)
   return abs(obj1.x - obj2.x) < (obj1.w + obj2.w) / 2
         and abs(obj1.y - obj2.y) < (obj1.h + obj2.h) / 2
end

timer = (function()
   local sts = {
      update = function(e)
         for i = 1, #e.l do
            e.l[i].t -= 1 if e.l[i].t <= 0 then
               e.l[i].f() deli(e.l, i) return
            end
         end
      end,
      start = function(e, t, f) add(e.l, { t = t, f = f }) end,
      reset = function(e) e.l = {} end
   }
   sts.__index = sts
   return setmetatable({ l = {} }, sts)
end)()
function hcenter(s)
   return 64 - #s * 2
end
function po(t, x, y, c, bg)
   bg = bg or 7
   c = c or 0
   x = x or 2
   y = y or 121
   ?"\#" .. c .. t, x, y, bg
end

function update_camera()
   local ocamx, ocamy = camx, camy
   camx = lerp(roomx - 64, camx, 0.1)
   camy = lerp(roomy - 64 - 4, camy, 0.1)
   camrx -= ocamx
   camry -= ocamy
   update_shake()
end

function update_shake()
   if abs(shkx) < 0.5 and abs(shky) < 0.5 then
      shkx = 0
      shky = 0
   else
      shkx *= -0.6 - rnd(0.2)
      shky *= -0.6 - rnd(0.2)
   end
end

function rndrange(low, high)
   if (not high) high, low = low, -low
   return rnd(high - low) + low
end
function start_coroutine(fcn, id)
   coroutines[id] = {}
   coroutines[id].fcn, coroutines[id].tic = cocreate(fcn), 0
   local status
   status, coroutines[id].tic = coresume(coroutines[id].fcn)
end
function update_coroutines()
   local status
   for id, routine in pairs(coroutines) do
      if costatus(routine.fcn) == 'dead' then
         coroutines[id] = nil
      elseif routine.tic > 0 then
         routine.tic = routine.tic - 1
      else
         status, routine.tic = coresume(routine.fcn)
      end
   end
end

function group(name) return all(objs[name]) end

-- helper: get room key from world coords
function room_key(x, y)
  return flr(x / 128) .. "," .. flr(y / 128)
end

-- add object to its room's list
function add_to_room(obj)
  if not obj.x or not obj.y then return end
  local key = room_key(obj.x, obj.y)
  if not rooms[key] then rooms[key] = {} end
  add(rooms[key], obj)
  obj._room_key = key
end

-- remove object from old room, add to new room
function update_room_membership(obj)
  if not obj.x or not obj.y then return end
  local new_key = room_key(obj.x, obj.y)
  if obj._room_key != new_key then
    -- remove from old room
    if obj._room_key and rooms[obj._room_key] then
      del(rooms[obj._room_key], obj)
    end
    -- add to new room
    add_to_room(obj)
  end
end

-- remove object from any room
function remove_from_room(obj)
  if obj._room_key and rooms[obj._room_key] then
    del(rooms[obj._room_key], obj)
  end
  obj._room_key = nil
end

function get_objs_in_room(group_name, room_x, room_y)
  -- fast lookup: check if ingredients, use rooms table
  if group_name == "ingr" then
    local key = room_x .. "," .. room_y
    return rooms[key] or {}
  end
  -- fallback for other groups: slow search (shouldn't happen often)
  local res = {}
  local rx_min = room_x * 128
  local rx_max = (room_x + 1) * 128
   local ry_min = room_y * 128
   local ry_max = (room_y + 1) * 128
   for obj in all(objs[group_name]) do
      if obj.x >= rx_min and obj.x <= rx_max and obj.y >= ry_min and obj.y <= ry_max then
         add(res, obj)
      end
   end
   return res
end

function update_objects()
   local uobjs = objs.to_update
   local rx_min = rx * 128
   local rx_max = (rx + 1) * 128
   local ry_min = ry * 128
   local ry_max = (ry + 1) * 128
   
   for obj in all(uobjs) do
      -- always update player, following objects, and objects that don't have x/y or are in the current room
      if obj == pl or obj.always_update or not obj.x or not obj.y then
         obj:update()
      elseif game_state == "playing" and (obj.x >= rx_min and obj.x <= rx_max and obj.y >= ry_min and obj.y <= ry_max) then
         obj:update()
      end
   end
end

function register_to_regs(o)
   -- if #objs.to_update > 45 then
   --    return
   -- end
   for reg in all(o.regs) do
      add(reg, o)
   end
end

function delete_registered(o)
   remove_from_room(o)
   for reg in all(o.regs) do
      del(reg, o)
   end
end
function stay_in_box(obj, x1, y1, x2, y2)
   obj.x = clamp(obj.x, x1 + obj.w / 2, x2 - obj.w / 2)
   obj.y = clamp(obj.y, y1 + obj.w / 2, y2 - obj.h / 2)
end

function all_colors_to(c)
   if c then
      for i = 0, 15 do
         pal(i, c)
      end
   else
      pal()
   end
end

function lerp(a, b, i) return i * a + (1 - i) * b end
function clamp(a, mi, ma) return min(max(a, mi), ma) end

function add_shake(p)
   local a = rnd(1)
   shkx += p * cos(a)
   shky += p * sin(a)
end

-- check if a tile at world coordinates is solid (rock)
function is_solid_tile(wx, wy)
  local tx = flr(wx / 8)
  local ty = flr(wy / 8)
  return fget(mget(tx, ty), 0)
end

-- check what type of special tile is at world coordinates
function get_tile_type(wx, wy)
  local tx = flr(wx / 8)
  local ty = flr(wy / 8)
  local tile = mget(tx, ty)
  
  if fget(tile, 0) then
    return "rock"
  elseif fget(tile, 1) then
    return "chest"
  elseif fget(tile, 2) then
    return "rare_item"
  end
  
  return nil
end