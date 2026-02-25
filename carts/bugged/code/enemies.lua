
function add_en(ax, ay, ani, brn, delay, isboss,name)
   local e = makespr(ax, ay)
   e.name, e.hp, e.fr, e.brain, e.bri, e.isclone, e.wait, e.movt, e.bulq, e.isboss, e.isdead, e.mirr, e.frx,e.fry = name or "enemy",enemy_hp, ani, brn, 1, false, delay, delay, {}, isboss, false, rnd({-1,1}),-3,rnd(split"-1.5,-1,1,1.5")
   function e:take_damage(dmg, p)
      if p.name != "player" or p.state != "alive" then return end
      if (e.name == "totem mini" and e.totem) e:kill(p)
      local x, y = e.x, e.y
      e.hp -= dmg
      e.flash = 6
      sfx(4)
      add_guts(x,y,1) 
      if e.hp < 1 and not e.isdead then
         add_particle(e.x , e.y ,12)
         freeze = 0.1
         e.anim_spd = 0
         if not isboss then
            e.isdead = true
            p.score += 0.00153 * multiplier
            timer:start(
               20,
               function()
                  local x,y = e.x,e.y
                  e:kill(p)
                  add_floater(x,y,tostr(0.00153 * multiplier,2))
                  add_random_pickup(x, y, "mult", 5)
                  add_particle(x, y ,6,8)
                  sfx(6)
               end
            )
         else 
            e:kill(p)
         end
         return
      end
   end
   function e:kill(p)
      kills += 1
      if (e.name=="links totem") totem=true
      add_guts(e.x, e.y,4) 
      if e.isboss then
         if not e.isdead then
            e.isdead = true
            add_particle(e.x, e.y, 9)
            start_coroutine(explodeboss, "explode")
            p.score += 1 * multiplier
         end
         return
      end
      del(enemies, e)
   end
   function e:draw() 
      anim(e)
   end
   if isboss then
      reachbos, e.w, e.h, e.sz, e.anim_spd,currentboss,e.hp =true, 16, 16, 12, 0.3,e, 80*(loop+1)+(kills/4) 
      
      add_particle(e.x-4, e.y-4,8,7)
      function e:shadow()
         if(t%2==0)ovalfill(e.x-5,e.y + 5,e.x + 12 ,e.y +15,0)
      end
      function e:draw()
         if e.name == "grammostola anthracina" then 
            color(6)
            for i = 0, 4 do 
               line( i*17+(e.x * 0.5) +  rnd(2),0,e.x+4,e.y)
            end
            for x = 0, 4 do 
               line( rnd(2), x*17+(e.y * 0.5),e.x+4,e.y)
               line(128+ rnd(2), x*17+(e.y * 0.5),e.x+4,e.y)
            end
         end
         if (not e.isdead) print(e.name, hcenter(e.name), 1) --po(e.hp, e.x-5,10, 0)
         local sprx,spry = e.x - 4,e.y - 4
         e.a_fr =  e.fr[flr(t * e.anim_spd) % # e.fr + 1]

         if e.shake > 0 then
            e.shake -= 1
            sprx += sin(t / 7) * 2
         end
         spr(e.a_fr, sprx, spry)
         if e.flash > 0 then
            e.flash -= 1
            pal(red_pal)
            spr(e.a_fr, sprx, spry, 2, 2)
         else
            outline_sprite(e.a_fr, sprx, spry, 2, 2)
         end
         pal()
      end
   end
   add(enemies, e)
   return e
end

function doenemies()
   for e in all(enemies) do
      if e.isdead then
         if not e.isboss then
            e.y += e.frx
            e.x -= e.fry
            e.frx += 0.25
            e.fry *= 0.95
         end
         e.spd = 0
         e.wait = 100
      end
      if e.wait > 0 then
         e.wait -= 1
      elseif e.dist <= 0 then
         dobrain(e)
      end

      if e.movx then
         --★
         e.x+=(e.movx-e.x)/35
         e.y+=(e.movy-e.y)/35
         if dist(e.x,e.y,e.movx,e.movy)<1 then
             e.x,e.y=e.movx,e.movy
             e.movx=nil
            end
        else
            if e.flw  then
            
             e.adrt=atan2(pl.y-e.y,pl.x-e.x)
             e.flw=dist(pl.x,pl.y,e.x,e.y)>30
            end
            
            if e.aspt then
             e.spd+=mid(-e.asps,e.aspt-e.spd,e.asps)
             if e.spd==e.aspt then
              e.aspt=nil
             end
            end
            
            if e.adrt then
            --  if abs(e.adrt-e.ang)>0.5 then
            --   e.adrt-=sgn(e.adrt-e.ang)
            --  end
             e.ang+=mid(-e.adrs,e.adrt-e.ang,e.adrs)
             if e.ang==e.adrt then
              e.adrt=nil
             end
            end
            
            -- e.sx=sin(e.ang)*e.spd
            -- e.sy=cos(e.ang)*e.spd
         e.dist=max(0,e.dist-abs(e.spd))
         e.x+=sin(e.ang)*e.spd
         e.y+=cos(e.ang)*e.spd
        end
      e.age += 1

      if not onscreen(e) and not e.isboss then
         del(enemies, e)
      else
         dobulq(e)
      end
   end
end

function dobrain(e, depth)
   local depth = depth or 1
   if (depth > 100) return 0

   local mybra = brains[e.brain]
   local quit = false
   if e.bri < #mybra then
      local cmd = mybra[e.bri]
      local par1 = mybra[e.bri + 1]
      local par2 = mybra[e.bri + 2]
      if cmd == "hed" then
         e.ang = par1*e.mirr
         e.spd = par2
         e.aspt = nil
         e.flw = false
         e.anim_spd = 0.3
      elseif cmd == "wai" then
         e.wait = par1
         e.dist = par2
         quit = true
         e.anim_spd = 0.3
      elseif cmd == "asp" then
         e.aspt = par1
         e.asps = par2
      elseif cmd == "adr" then
         e.adrt = par1*e.mirr
         e.adrs = par2*e.mirr
         e.flw = false
      elseif cmd == "got" then
         e.brain = par1
         e.bri = par2 - 3
      elseif cmd == "lop" then
         e.loop = e.loop and e.loop + 1 or 1
         if e.loop < par1 then
            e.bri = par2 - 3
         else
            e.loop = 0
         end
      elseif cmd == "fir" then
         if over then return end
         e.shake = 10
         e.anim_spd = 0.4
         if e.isboss then
            sfx(rnd(split2d"25,26,27|28,29,30|31,32,33"[region]))
            add_shockwave(e.x + 4, e.y + 4, 2, 20, 2)
         end
         patshoot(e, par1, par2*e.mirr)
      elseif cmd == "clo" then
         for i = 1, par1 do
            local clone = add_en(e.x, e.y, e.fr, e.brain, 0)
            clone.name = e.name
            clone.ang = e.ang
            clone.spd = e.spd
            clone.bri = e.bri + 3
            clone.wait = i * par2
            clone.isclone = true
         end
      elseif cmd == "flw" then
         e.flw = true
         e.adrs = par1
      elseif cmd == "pos" then
         e.movx=par1
         e.movy=par2
      end
      e.bri += 3
      if quit then return end
      dobrain(e, depth + 1)
   end
end