function add_particle(x, y, sz, col)
  for i = 3, 5 do
    local par = {
      x = x + 4,
      y = y + 4,
      sz = rnd(sz) + sz,
      col = col or -1
    }
    par.spd_x = sz == 2 and 0 or rndrange(-1, 1)
    par.spd_y = rndrange(-0.5, 0.5)
    function par:draw()
      if par.col == -1 then
          col = 7
      else
        col = par.col
      end
      local half = par.sz / 2
      ovalfill(
        par.x - half,
        par.y - half,
        par.x + half,
        par.y + half,
        col
      )
      par.sz *= 0.9
      par.x += par.spd_x
      par.y += par.spd_y + global_spd * 0.5
      par.spd_x *= 0.95
      if par.sz < 0.4 then
        del(particles_l, par)
      end
    end
    add(particles_l, par)
  end
end

function add_guts(x, y, num)
  for i = 0, num do
    local guts = {
      sp = rnd(split "106,107,108,109,110,111"),
      x = x,
      y = y,
      ax = rndrange(-2, 2),
      ay = rndrange(-3, 2),
      age = t+50
    }
    function guts:anim()
      guts.x += guts.ax
      guts.y += guts.ay
      guts.ax *= 0.85
      guts.ay *= 0.85
      if (guts.age <t) del(leaves, guts)
    end
    add(
      leaves, guts
    )
  end
end
function add_blocker(num,val,x,y)
  for i = num, 1, -1 do
    local guts = makespr(x or rnd(119)+1, y or -rnd(128))
    guts.sp = val and 141 or((frog) and rnd(split"84,85,100,101")or rnd(split2d("125,126,127|122,123,124|117,118,119|171,172,173")[region])) 
    function guts:take_damage() 
      add_particle(guts.x , guts.y, 5, -1)
      add_random_pickup(guts.x-4 , guts.y, "mult", 5) 
      sfx(17)
      if(val)add_pickup(x, y, "flower", upgrades[val][rnd(split "1,2")])
      del(leaves, guts) del(blockers, guts)
    end
    function guts:anim()
      if (guts.y > 120) del(leaves, guts) del(blockers, guts)
    end
    add(leaves, guts)
    add(blockers, guts)
  end
end
function add_shockwave(x, y, s, ag, szp)
  local par =  {
    x = x + rndrange(-1, 1),
    y = y,
    sz = s,
    age = ag,
    szp = szp
  }
  function par:draw() 
    par.y += global_spd * 0.5
    oval(
       par.x - par.sz,
       par.y - par.sz,
       par.x + par.sz,
       par.y + par.sz,
       rnd(split " 7, 9, 10 ")
    )
    par.sz += par.szp
    par.szp -= par.szp / 10
    par.age -= 0.5
    if par.age < 0.05 then
       del(shockwaves_s, par)
    end
  end
  add( shockwaves_s,par )
end

function add_random_pickup(x,y, pick, chance) 
  if (rnd(10) > chance-max_chance) add_pickup(x + rnd(8), y+ rnd(8), pick)add_random_pickup(x,y+2, pick, shovel.chance) 
end
-- drop_rate = split "1,2,2,3,3,3,4,4,4,4,5,5,5,5,5"
function add_pickup(x, y, name, flower, desc)
  if over then return end
  local up = makespr(x, y)
  up.sz,up.name,up.spd_x,up.spd_y,up.anim_spd,up.passive,up.offset,up.bob,up.val=8,name or"pickup",rndrange(-1,1),-1.5+rnd(0.5),rnd(0.1)+0.25,nil,rnd(3),true,22
  if name == "mult" then
      up.fr = {up.val}
  elseif flower ~= nil then
      up.fr = {flower.sp}
  end

  function up:draw()
      local x, y = up.x, up.y
      if name == "flower" and flower ~= nil and global_spd == 0 and desc ~= -1 and not over then
          po(flower.desc..(flower.cost!=0 and "\ncost: "..flower.cost.."♥" or ""), up.x-18, up.y + 12,0,6)
      end
      anim(up)
      if y > 128 then
          del(pickups, up)
      end
      if eq_flowers[dia] or name=="flower" or shooting then up.y +=  global_spd * 0.5
      else
        up.x += (pl.x-up.x)/10
        up.y += (pl.y-up.y)/10
      end
  end

  function up:collide(b)
    local x, y = b.x, b.y
      if b.state != "dead" then
        if flower ~= nil and b.hp-flower.cost > 0 then 
          sfx(13)
          b:take_damage(flower.cost,up)
            flower:passive()
            eq_flowers[flower] = true
            if flower.isbullet then
              if (#eq_flowers > fl_size) eq_flowers[eq_flowers[1]] = false del(eq_flowers, eq_flowers[1])
              add(eq_flowers, flower)
            end
            if desc ~= -1 then
                start_coroutine(done_picking, "picking" .. wave)
                if flower.isrelic then
                    relics[flower] = true
                    add(relics, flower)
                end
            end
          elseif flower ~= nil then
            b.shake = 1
            b.flash = 1
            up.shake = 1
            sfx(10)
            return
          else 
        sfx(13)
        multiplier += eq_flowers[dia] and 0.13 or 0.26
        b.score += 0.00003 * multiplier
        b.cryst += eq_flowers[dia] and 2 or 1
        b.cry..="V"
        if (b.cryst > 9) b:increase_hp() b.cryst = 0 b.cry=""
          end
      end
      add_shockwave(x + 4, y - 4, 1, 10, 1)
      del(pickups, up)
  end
  add(pickups, up)
  return up
end

function add_floater(x, y, text)
  local f = {
    x = x,
    y = y,
    age = 30,
    text = text
  }
  function f:draw()
    local x = f.x - #f.text / 2
    print(f.text, x + 1, f.y + 1, 0)
    print(f.text, x, f.y, rnd(split "7, 9, 12"))
    f.y += global_spd /2
    f.age -= 0.85
    if f.age < 0 then
      del(floaters, f)
    end
  end
  add(floaters, f)
end
function spawnenemy()
  if (over) return
  local rn = loop>0 and rnd(split "1,2,3,4") or rnd(split"1,2")
  local sp,br = rn + enemyspr_index,rn + enemybra_index
  if loop > 1 and rnd() > 0.5 then 
    sp = rnd(split "1,2,3,4, 5,6,7,8, 9,10,11,12")
    br = split "1,2,3,4,9,10,11,12,17,18,19,20"[sp]
  end
  add_en(rnd(72) + 24, -8, en_spr[sp], br, 0).name = split"pollenwap,stingy,nectarbane,keeper,spindle,silksprite,spinerling,webwisp,twinkle,dewdrop,fuzzlet,lunaflit,null"[sp]
end
function spawnwave()
  yield(50)
  local initialDelay, num = enemy_delay,spawn_num or enemy_max
  spawning = true
  for i = 1, num  do
    spawnenemy()yield(initialDelay)initialDelay *= 0.95
  end
  yield(20)spawning,spawn_num=false
  if (not flower_room) nextwave()
end

function spawn_enemies_num(num) 
  spawn_num = num
  start_coroutine(spawnwave, "spawnwave")
end

function nextwave()
  if (over) return
  wave += 1
  add_blocker(15)
  if wave % 9 == 0 then
    music(-1,500)
    timer:start(
      350,
      function()
        music(8,500)
        enemybra_index += 8
        if enemyboss_index == 1 then
          add_en(60, 50, { 42, 44, 46 }, 8, 10, true,"bombylius major")
          if (wave > 18) normal_fade = -20
        elseif enemyboss_index == 2 then
          add_en(60, -8, { 200, 202, 204 }, 13, 10, true,"grammostola anthracina")
          normal_fade = 0
        elseif enemyboss_index == 3 then
          add_en(60, 40, { 232, 234, 236 }, 21, 10, true,"psychodidae")
        end
      end
    )
    add_leaf_platform(region)
    start_coroutine(slowdown, "slowdown")
    enemyspr_index += 4
  elseif wave % 3 == 0 then
    flower_room = true
    spawn_enemies_num(3) 
    init_flower_room()
  else 
    start_coroutine(spawnwave, "spawnwave")
  end
  _drw,_upd=draw_game,update_game
end


function explodeboss()
  music(-1)
  multiplier = 1
  local x,y
  for i = 1, 20 do
    x, y = currentboss.x + 4, currentboss.y + 4
    start_coroutine(bullet_cancel, 'bullet_cancel')
    add_particle(x, y, 12)
    sfx(5)
    yield(20 - i)
  end
  yield(40)
  sfx(8)
  shake,freeze = 12,10
  add_blocker(1,region,60,60)
  add_shockwave(x, y, 2, 20, 2)
  del(enemies, currentboss)
  if enemyboss_index == 1 then
    snowing = false
    ground_col,iswater = 5,false
  elseif enemyboss_index == 2 then
    iswater,ground_col = true,4
  elseif enemyboss_index == 3 then
    enemyboss_index,enemybra_index,enemyspr_index = 0,0,0
    ground_col=12
    if rnd() > 0.3 then 
      snowing,ground_col=true,6
    end
    enemy_max += 2
    enemy_delay *= 0.85
    enemy_hp += 1
  end
  conf *= 0.9
  music(1)
  currentboss=fade(80, normal_fade, 35)
  enemyboss_index += 1
  region += 1
  if (region > 3) region,frog=1,true loop += 1
end
