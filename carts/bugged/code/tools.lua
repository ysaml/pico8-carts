

function makespr(x, y)
   local p = {hash = rnd(9999.99),name = "",fr = {},anim_spd = 0.03,sp = 0,outline = true,x = x,y = y,sx = 0,sy = 0,ang = 0,spd = 0,dist = 0,hp = 3,age = 0,flash = 0,shake = 0,dir = 0,spd_x = 0,spd_y = 0,inv = 0,h = 8,w = 8,sz = 8}

   function p:shadow()
      ovalfill(p.x-1,p.y + 5,p.x + 8 ,p.y + 11,0)
   end
   return p
end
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
function play_sfx(sf)
   foreach(sf,function(s) sfx(s) end)
end
function onscreen(obj)
   if(obj.x < -10)return false
   if(obj.y < -12)return false
   if(obj.x > 138)return false
   if(obj.y > 136)return false
   return true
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
   ?"\#"..c.. t, x, y, bg
end
function outline_sprite(n, x, y, w, h)
   h = h or 1
   w = w or 1
   pal(blk_pal)
   spr(n, x + 1, y, w, h)
   spr(n, x - 1, y, w, h)
   spr(n, x, y + 1, w, h)
   spr(n, x, y - 1, w, h)
   pal()
   spr(n, x, y,w,h)
end

function shuffle_table(tbl)
   for k = 1, #tbl do
      local rnd_ind = flr(rndrange(1, k))
      tbl[k], tbl[rnd_ind] = tbl[rnd_ind], tbl[k]
   end
end
function doshake()
   local shakex,shakey = rndrange(-shake, shake),rndrange(-shake, shake)
   camera(shakex, shakey)
   if shake > 10 then
      shake *= 0.95
   else
      shake -= 0.85
      if (shake < 0) shake = 0
   end
end

function rndrange(low, high)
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
   coroutines[id].fcn,coroutines[id].tic = cocreate(fcn),0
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