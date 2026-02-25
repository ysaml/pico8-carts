function update_game()

   foreach(players,'update')
   foreach(bullets,'update')
   doenemies()
   col(players, enemies)
   col(pickups, players)
   col(bullets, enemies)
   col(bullets, blockers)
   for a in all(players) do
      for b in all(en_bullets) do
         if check_col(a, b) then
            if a.inv < 0 then
               a:collide(b)
            end
         end
      end
   end
   dobuls(en_bullets)
end


function col(aa, bb)
   for a in all(aa) do
      for b in all(bb) do
         if check_col(a, b) then
            a:collide(b)
         end
      end
   end
end
function update_start()
   selx *= 0.9
   if (abs(selx)<0.8) selx =0
   global_spd = 0
   if btnp() != 0 then 
      sfx(14)
      if not showoptions then
         showoptions = true
         return
      end
   end
   if selectedoption<2 then 
      if (btnp(0)) selectedsp-=1 selx=-10
      if (btnp(1)) selectedsp+=1 selx=10
      if selectedsp < 1 then 
         selectedsp=#psps 
      elseif selectedsp>#psps then 
         selectedsp=1
      end
   end
   if btnp(2) then
      selectedoption -= 1
   elseif btnp(3) then
      selectedoption += 1
   elseif btnp(5) then
      if btn(0) then 
         ruffa = true
      end
      if selectedoption > 1 or selectedsp > skin then
         return 
      elseif emode=="starting" then return end
      sfx(15)
      add_player(60, 90)
      _drw,_upd = draw_game,update_game
      nextwave()
      emode = "starting"
      global_spd = 1
   end
   selectedoption = mid(1, selectedoption, 3)
end

function update_over()
   update_game()
   if btn(❎) and btn(🅾️) then
      if emode=="ending"  then return end
      fade(0, -100, 20)
      emode = "ending"
      
      timer:start(
         25,
         function()
            resetgame()
         end
      )
   end
end