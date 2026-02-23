foreach = (function()
   local p8foreach = foreach
   return function(table, argument)
      if type(argument) == 'function' then
         p8foreach(table, argument)
      else
         for element in all(table) do
            element[argument](element)
         end
      end
   end
end)()
function unpack_split(...)
   return unpack(split(...))
end

function dist(x1, y1, x2, y2)
   local dx, dy = x2 - x1, y2 - y1
   return sqrt(dx * dx + dy * dy)
end

function check_col(a, b)
   return abs(a.x - b.x)
         + abs(a.y - b.y) <= max(a.sz, b.sz)
end
function shallow_copy(t)
   local t2 = {}
   for k, v in pairs(t) do
      t2[k] = v
   end
   return t2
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
   ?"\#" .. c .. t, x, y, bg
end

function shuffle_table(tbl)
   for k = 1, #tbl do
      local rnd_ind = flr(rndrange(1, k))
      tbl[k], tbl[rnd_ind] = tbl[rnd_ind], tbl[k]
   end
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
function split2d(s)
   local arr = split(s, "|", false)
   for k, v in pairs(arr) do
      arr[k] = split(v)
   end
   return arr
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
function update_objects()
   local uobjs = objs.to_update
   for obj in all(uobjs) do
      obj:update()
   end
end

function register_to_regs(o)
   for reg in all(o.regs) do
      add(reg, o)
   end
end

function delete_registered(o)
   for reg in all(o.regs) do
      del(reg, o)
   end
end
function stay_in_box(obj, x1, y1, x2, y2)
   obj.x = clamp(obj.x, x1 + obj.w / 2, x2 - obj.w / 2)
   obj.y = clamp(obj.y, y1 + obj.w / 2, y2 - obj.h / 2)
end

function group(name) return all(objs[name]) end

--- utilities ---
function deep_equals(o1, o2, ignore_mt)
   -- same object
   if o1 == o2 then return true end

   local o1Type = type(o1)
   local o2Type = type(o2)
   --- different type
   if o1Type ~= o2Type then return false end
   --- same type but not table, already compared above
   if o1Type ~= 'table' then return false end

   -- use metatable method
   if not ignore_mt then
      local mt1 = getmetatable(o1)
      if mt1 and mt1.__eq then
         --compare using built in method
         return o1 == o2
      end
   end

   -- iterate over o1
   for key1, value1 in pairs(o1) do
      local value2 = o2[key1]
      if value2 == nil or deep_equals(value1, value2, ignore_mt) == false then
         return false
      end
   end

   --- check keys in o2 but missing from o1
   for key2, _ in pairs(o2) do
      if o1[key2] == nil then return false end
   end
   return true
end

function all_colors_to(c)
   if c then
      for i = 0, 15 do
         pal(i, c)
      end
   else
      for i = 0, 15 do
         pal(i, i)
      end
   end
end

function lerp(a, b, i) return i * a + (1 - i) * b end
function clamp(a, mi, ma) return min(max(a, mi), ma) end

function add_shake(p)
   local a = rnd(1)
   shkx += p * cos(a)
   shky += p * sin(a)
end