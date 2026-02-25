
blk_pal = split "0,0,0,0,0,0,0,0,0,0,0,0,0,0,0"
red_pal = split "8,8,8,8,8,14,7,14,15,7,7,8,8,14,7"
function draw_game()
   rectfill(-8, -8, 128,6, 0)
   foreach(bullets,'shadow')
   foreach(players,'shadow')
   foreach(pickups,'shadow')
   foreach(enemies,'shadow')
   for obj in all(en_bullets) do
      if(t%2==0)ovalfill(obj.dx - 4,obj.dy - 0.5, obj.dx + 3, obj.dy + 7,0)
   end
   animate_objs({pickups,bullets,shockwaves_s,players})
   for obj in all(en_bullets) do
      local x, y,col = obj.dx, obj.dy, {7,rnd(split"9,8")}
      if(t%2==0)ovalfill(x - 3.5, y - 3.5,x + 3.5,y + 3.5,col[2])
      for i = 2.5, 1.5,-1 do 
         ovalfill(
            x - i,
            y - i,
            x + i,
            y + i,
            col[flr(i)]
         )
      end
   end
   animate_objs({enemies,particles_l,floaters})
   draw_hud()
   if (not currentboss and pl) po(tostr(pl.score,2).."" ,13 ,1, 0,7)
   if (pl) po("♥"..pl.hp, 12, 122 - pl.shake *0.15, 0,pl.hp > 1 and 8 or rnd(split "8, 9,4,4")) print("VVVVVVVVV",25,122,1) print(pl.cry,25,122,3)

   local xoffset = 105
   foreach(eq_flowers, function(fl) 
      spr(fl.sp, 2 + xoffset, 123 + sin(t * 0.05))
      xoffset-=10
   end)
   xoffset = 112
   if not currentboss then
      foreach(relics, function(rel)
      outline_sprite(rel.sp, 3 + xoffset, 0)
      xoffset -= 8 end)
   end
end

function animate_objs(objs)
   foreach(objs, function(o) 
      foreach(o, 'draw') end)
end

function anim(o)
   local sprx, spry = o.x, o.y
   o.a_fr = o.fr[flr(t * o.anim_spd) % #o.fr + 1]
   if (o.shake and o.shake > 0)o.shake -= 1 sprx += sin(t / 7) * 2.2
   if (o.bob) spry+= cos(t / 64) * 1.2 
   spr(o.a_fr, sprx, spry)
   if o.outline then
      if o.flash and o.flash > 0 then
         o.flash -= 1
         pal(red_pal)
         spr(o.a_fr, sprx, spry)
      else
         outline_sprite(o.a_fr, sprx, spry)
      end
   end
   pal()
end


function draw_hud()
   rectfill(0, 121, 128, 140, 0)
   pal(pink_pal)
   spr(142,-4, 112, 2, 2)
   spr(142,116, 112, 2, 2,true)
   spr(174,-4, 0, 2, 2)
   spr(174,116, 0,2, 2,true)
   pal()
end

function draw_start()
   draw_game()
   rectfill(16, 121, 116, 140, 0)
   if showoptions then
      local title,
      mtxt,
      sp1,
      y=
      "   made by spilledspaghet\nand thanks to my ♥🐱ruffaˇ",
      {"start","scores","credits"},
      psps[selectedsp]+1,
      80
      local offset,k= selectedoption == 1 and 0 or selectedoption == 2 and 8 or 16,"kill "..(skin*10).." to unlock a new skin"
      rectfill(0, y + offset - 1, 128, 5 + y + offset, 5)
      for i = 1, 3 do
         ?mtxt[i], hcenter(mtxt[i]), y + (i - 1) * 8, 3
      end
      if (selectedoption==2) po("highscore", hcenter("highscore"),10, 3,0) po(tostr(high[1],2), hcenter(tostr(high[1],2)), 20, 3,rnd(split"0,0,5,5,5,5,5"))
      if (selectedoption==3) print(title, 10,105, 9, 0)
      if offset==0 then 
         local t
         if skin<#psps then po(k, hcenter(k),10,3,5) end
         if selectedsp > skin then
            pal(blk_pal) 
            spr(sp1+selx,60,90)
            pal()
            t="< locked >"
         else
            dset(2,selectedsp)
            outline_sprite(sp1+selx, 60, 90)
            t="<    >"
         end
         po(t, hcenter(t), 102, 3,0)
      end
      -- print("flower party", hcenter("flower party"), 122, 3)
      print("V0.5", 13,122, 3)
   else 
      po("press any button", hcenter("press any button"),80, 3,0)
   end
end

function draw_over()
   draw_game()
   rectfill(0, 40, 128, 92, 0)
   if (newhigh) po("          new highscore          ",0, 10, 7,5) po(tostr(high[1],2), hcenter(tostr(high[1],2)), 20, 7,rnd(split"5,4"))
   if (unlck) po("       unlocked new skin!        ",0, 10, 7,5) 
   -- po("★you died!★", 40, 44, 1,3)
   po("★ you are ★", 38, 38, 0,6)
   pal(pink_pal)
   spr(160, 28, 44,  9,2)
   pal()
   ?"killed by a "..killer, hcenter("killed by a "..killer),61,4
   color(5)
   cursor(50,70)
   ?"waves: "..wave
   ?"kills: "..kills
   ?"loops: "..loop
  
   po("press ❎+🅾️ to continue", 19, 90, 0,6)
end
