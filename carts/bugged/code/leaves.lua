leaves_table = split "76,77,78,79,92,93,94,95"
mini_flowers_table = split "96,97,98,80,81,82"
leaves_x = split " 116, 4,3 2, 118 ,7,121,122,120"
leaves_y = split "2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 54, 56, 58, 60, 62, 64, 66, 68, 70, 72, 74, 76, 78, 80, 82, 84, 86, 88, 90, 92, 94, 96, 98, 100, 102, 104, 106, 108, 110, 112, 114, 116, 118, 120, 122, 124, 126, 128"
pink_pal = split "1,2,3,4,5,6,7,8,9,10,11,12,13,14,0"
snow_pal = split "1,2,6,4,5,13,7,8,9,10,11,12,13,14,0"
spidy_grass = split"198,199,214,215,207,223,198,199,214"
mud_grass = split"230,231,246,247"
field_grass = split"88,89,104,105,120,121"
dirt_tiles = split "87,86,102,103"
function create_leaves()
   webs,mud,field,leaves,platform = {},{},{},{}
   for iy = 0, 19 do
      add(
         leaves, {
            x = 7,
            y = iy * 7,
            sp = rnd(leaves_table),
            fl = false
         }
      )
      add(
         leaves, {
            x = 113,
            y = iy * 7,
            sp = rnd(leaves_table),
            fl = true
         }
      )
      if (rnd() > 0.5) add( leaves, { x = rnd(leaves_x),y = rnd(leaves_y),sp = rnd(mini_flowers_table)})
   end
   for i = 1, 25 do
      local x,y = rnd(90)+16, rnd(128)
      add(
         webs, {
            x = x,
            y = y,
            sp = rnd(spidy_grass)
         }
      )
      add(
         mud, {x = x,y = y,sp = rnd(mud_grass)
         }
      )
      add(
         field, {
            x = x,
            y = y,
            sp = rnd(field_grass)
         }
      )
   end
   region_grasses = { field,webs, mud}
end

function draw_leaves()
   rectfill(8, 0, 14, 128, 1)
   rectfill(113, 0, 129, 128, 1)
   pal(snowing and snow_pal or pink_pal)
   if platform != nil then
      rectfill(platform.x, platform.y, 128, platform.y + 108, 3)

      for leaf in all(platform.leaves) do
         leaf.y += global_spd * 0.5
         leaf.w = leaf.w or 1
         leaf.h = leaf.h or 1
         spr(leaf.sp, leaf.x, leaf.y, leaf.w, leaf.h)
       
      end
      for fl in all(platform.flowers) do
         fl.y += global_spd * 0.5
         spr(fl.sp, fl.x, fl.y)
      end
      platform.y += global_spd * 0.5
      if platform.y > 140 then
         platform = nil
      end
   end
   
   if (titley < 128) titley += global_spd * 0.5 spr(128, 12, titley,  13,2)
   foreach(blockers,'shadow')
   rectfill(-8, 0, 8, 127, 3)
   rectfill(118, 0, 138, 127, 3)
   for leaf in all(leaves) do
      if leaf.anim != nil then 
         leaf:anim()
      else
         if leaf.y > 128 then
            leaf.y = -7
            leaf.y = ceil(leaf.y) + 0.5
         end
      end
      spr(leaf.sp, leaf.x, leaf.y, 1, 1, leaf.fl)
      leaf.y += global_spd * 0.5
   end
      for leaf in all(region_grasses[region]) do
         leaf.y += global_spd * 0.5
         spr(leaf.sp, leaf.x, leaf.y)
         if leaf.y > 128 then
            leaf.y = -rnd(10)
            leaf.x = rnd(128)
            leaf.y = flr(leaf.y) + 0.5
         end
      end

   pal()
end

function add_leaf_platform(region)
   local current_tiles = dirt_tiles
   platform = {
      x = 0, y = region==0 and 10 or -122, leaves = {}, flowers = {}, stone = {}
   }

   if region == 1 then
      current_tiles = split "32,33"
      add(
         platform.leaves, {
            x = 56,
            y = -70,
            sp = 48,
            w = 2,
            h = 1
         }
      )
   elseif region == 2 then
      current_tiles = spidy_grass
   elseif region == 3 or region == 4 then
      current_tiles = mud_grass
   end
   for iy = 1, 13 do
      add(
         platform.leaves, {
            x = iy * 8 + 4,
            y = platform.y +108,
            sp = rnd(split "74,75")
         }
      )
      add(
         platform.leaves, {
            x = iy * 8 + 4,
            y = platform.y-8,
            sp = rnd(split "90,91")
         }
      )
   end
   for x = 1, 14 do
      for y = 1, 12 do
         p = rnd(1)
         if p > 0.9 then
            add(
               platform.flowers, {
                  x = x * 8,
                  y = platform.y + y * 8,
                  sp = rnd(current_tiles)
               }
            )
         elseif p > 0.4 then
            add(
               platform.flowers, {
                  x = rnd(112)+16,
                  y = platform.y + rnd(100),
                  sp = rnd(mini_flowers_table)
               }
            )
            add(
               platform.flowers, {
                  x = x * 8,
                  y = platform.y + y * 8,
                  sp = rnd(dirt_tiles)
               }
            )
         end
      end
   end
end