function create_obj(x, y)
  return {
    x=x or 0, y=y or 0,
    vx=0, vy=0,
    w=4, h=4,
    z=0, c=0,
    animt=0,
    faceleft=false,
    draw=draw_self,
  }
end

function create_smoke(x, y, spd, c)
  local a = rnd(1)
  local spd = 0.25 * spd + rnd(0.5 * spd)
  local s = {
    x = x,
    y = y,
    vx = spd * cos(a),
    vy = spd * sin(a),
    c = 7,
    r = rndrange(1, 5),
    update = update_smoke,
    draw = draw_smoke,
    regs = { objs.to_update, objs.to_draw[3] }
  }

  register_to_regs(s)
end

function update_smoke(s)
  s.x += s.vx
  s.y += s.vy
  s.vy -= 0.025
  s.vx *= 0.8
  s.r *= 0.95
  s.c = s.r < 2 and (s.r < 1.5 and 5 or 6) or 7
  if s.r < 0.8 then
    delete_registered(s)
  end
end

function create_explosion(x, y, r, c)
  local e = {
    x = x,
    y = y,
    r = r,
    w = r,
    p = 0,
    c = c or 6,
    draw = draw_explosion,
    regs = { objs.to_draw[3] }
  }

  register_to_regs(e)
end

function create_bubble(x, y, spd)
  local a = rnd(100)
  local spd = 0.25 * spd + rnd(0.5 * spd)
  local s = {
    x = x,
    y = y,
    vx = (spd * cos(a)) + 1,
    vy = -spd,
    c = 7,
    r = rndrange(2, 4),
    update = update_bubble,
    draw = draw_bubble,
    regs = { objs.to_update, objs.to_draw[3] }
  }
  register_to_regs(s)
end

function update_bubble(s)
  s.x += s.vx
  s.y += s.vy
  s.vy *= 0.9
  s.vx *= 0.5
  s.r *= 0.98
  if s.r < 1.8 then
    s.c = 6
  end
  if s.r < 0.7 then
    delete_registered(s)
  end
end


function make_sparkle(x, y, r, col)
  local s = {
    x = x + 4,
    y = y + 4,
    r = r,
    col = col,
    dx = 0,
    dy = 0,
    draw = draw_sparkle,
    update = move_sparkle,
    regs = { objs.to_update, objs.to_draw[3] }
  }
  register_to_regs(s)
  return s
end
function draw_sparkle(s)
  circ(s.x - 4, s.y - 4, s.r, s.col)
end

function move_sparkle(s)
  if 0.5 > s.r then
    delete_registered(s)
  end
  s.x += s.dx
  s.y += s.dy
  s.r *= 0.95
end

function init_spawn_table()
  burger = split "food,food,food,trash"
end
function nxt_ord()
  if #objs.ingr < 5 then
     spawn_ingr(60, 60, "food")
     if rnd() < 0.5 then
        spawn_ingr(60, 60, "trash")
     end
  end
  yield(rndrange(120, 240))
  nxt_ord()
end

function spawn_ingr(x, y, ingr)
  local s = create_obj(x + rndrange(15), y + rndrange(15))
  s.z = -65
  s.vz = 1
  s.ang = 0
  s.buf = -1
  s.name = ingr
  s.state = "static"
  s.isfood = (ingr == "food")
  s.flr = false
  s.update = upd_ingr
  s.eat = function(s)
    delete_registered(s)
  end
  s.drop = function(s)
    sfx(4)
    s.vx, s.vy = pl.fx, pl.fy
    s.buf = 1
    s.flw, s.drp, s.bot = false, true
    if #pl.ingr == 1 then
      s.bot = nil
      pl.top = nil
    end
    if pl.ingr[2] then
      pl.top = pl.ingr[2]
      pl.ingr[2].bot = pl
    end
    for i = 3, #pl.ingr do
      if pl.ingr[i] then
        pl.top = pl.ingr[i]
        pl.ingr[i].bot = pl.ingr[i - 1]
      end
    end
    del(pl.ingr, s)
    del(pl.ingr_nam, s.name)
    create_explosion(s.x, s.y, 5)
  end
  s.regs = { objs.to_update, objs.to_draw[2], objs.ingr }
  register_to_regs(s)
end
function upd_ingr(s)
  if s.animt < 300 then
     s.animt += 0.5
  end
  s.buf = max(-1, s.buf - 0.1)
  if s.flr and collide_objobj(s, pl) and not s.flw and s.buf < 0 then
    s.bot = nil
    s.drp = create_explosion(s.x, s.y, 5)
    add(pl.ingr, s)
    add(pl.ingr_nam, s.name)
    sfx(6)
    s.flw = true
  end
  if s.flw then
    if not pl.top then
      pl.top = s
      s.bot = pl
    elseif not s.bot then
      s.bot = pl.top
      pl.top = s
    end
    if s.bot then
      local x, y = s.bot.x, s.bot.y
      if dist(x, y, s.x, s.y) > 12 then
        s.ang += mid(-1, atan2(y - s.y, x - s.x) - s.ang, 1)
        s.vx = sin(s.ang) * 1.5
        s.vy = cos(s.ang) * 1.5
      end
    end
  end
  -- move down
  if not s.flr then
    s.z += s.vz
    if s.z > 0 then
      s.flr = true
      create_explosion(s.x, s.y, 5)
    end
  else
    s.z = abs(sin(t / 128 + s.animt)) * 1.5
  end
  s.x += s.vx
  s.y += s.vy
  stay_in_box(
    s,
    roomx - roomw * 4,
    roomy - roomw * 4 - 2,
    roomx + roomw * 4 - 1,
    roomy + roomw * 4 - 3
  )
end

function create_enemies()
  if (#objs.en < 1) create_fish(64, 64)
  yield(300)
  start_coroutine(create_enemies, "create_enemies")
end

function create_fish(x, y)
  local f = create_obj(x, y)
  f.w = 6
  f.target_x = x
  f.target_y = y
  f.wander_radius = 40
  f.acc = 0.2
  f.maxspd = 1
  f.wander_timer = 0
  f.wander_dir = rnd(1)
  f.poison = false
  f.poison_timer = 0
  f.name = "fish"
  f.state = "wander"
  f.animt = rnd(0.05)
  f.update = update_fish
  f.kill = function(e)
    create_explosion(e.x, e.y, 12)
    delete_registered(e)
    sfx(8)
  end
  f.regs = { objs.to_update, objs.to_draw[2], objs.en }
  register_to_regs(f)
end

function update_fish(f)
  f.animt += 0.01
  
  -- handle poison effect
  if f.poison then
    f.c = 11  -- green color
    f.poison_timer -= 1
    if f.poison_timer <= 0 then
      f.poison = false
      f.c = 0  -- back to normal
    end
  end
  
  -- find nearest ingredient
  local nearest = nil
  local nearest_dist = 999
  for ingr in all(objs.ingr) do
    if ingr.flr and not ingr.flw then  -- only floor ingredients not following player
      local d = dist(f.x, f.y, ingr.x, ingr.y)
      if d < nearest_dist then
        nearest = ingr
        nearest_dist = d
      end
    end
  end
  
  if f.state == "wander" then
    -- pick a new room position once we reach the current target
    local dist_from_target = dist(f.x, f.y, f.target_x, f.target_y)
    if dist_from_target < 3 then
      f.target_x = rndrange(0,128)
      f.target_y = rndrange(0, 128)
    end
    -- move toward target (same logic as chase)
    local angle = atan2(f.target_x - f.x, f.target_y - f.y)
    f.vx += cos(angle) * f.acc * 0.7
    f.vy += sin(angle) * f.acc * 0.7
    -- switch to chase if ingredient nearby
    if nearest and nearest_dist < 30 then
      f.state = "chase"
      f.target = nearest
      f.wander_timer = 100
    end
  elseif f.state == "chase" then
    if f.target and nearest_dist < 40 then
      -- eat if close enough
      if nearest_dist < 4 then
        if t % 20 == 0 then
          sfx(7)
          f.target.shake = 5
        end
        f.wander_timer -= 1 -- short pause before wandering
        if f.wander_timer <= 0 then
          f.state = "eat"
        end
      else
        -- chase the target
        local angle = atan2(f.target.x - f.x, f.target.y - f.y)
        f.vx += cos(angle) * f.acc
        f.vy += sin(angle) * f.acc
      end
    else
      -- lost target, go back to wandering
      f.state = "wander"
      f.target = nil
    end
    
  elseif f.state == "eat" then
    -- brief pause after eating
    -- create effects based on food type
    if f.target.isfood then  -- good food
      for i = 1, 3 do
        create_smoke(f.x, f.y, rndrange(2, 4), 14)  -- pink heart color
      end
    else  -- junk food
      f.poison = true
      f.poison_timer = 100  -- 5 seconds at 60fps
      create_explosion(f.x, f.y, 8, 3)  -- green poison effect
    end
    
    -- remove from player's ingredient chain if it was following
    if f.target.flw then
      del(pl.ingr, f.target)
      del(pl.ingr_nam, f.target.name)
    end
    f.target.eat(f.target)  -- trigger the ingredient's drop logic
    f.target = nil
    f.wander_timer -= 1
    if f.wander_timer <= 0 then
      f.state = "wander"
      f.wander_timer = rndrange(60, 120)
    end
  end
  
  -- apply friction and speed limit
  f.vx *= 0.85
  f.vy *= 0.85
  
  local spd = sqrt(f.vx * f.vx + f.vy * f.vy)
  if spd > f.maxspd then
    f.vx = f.vx / spd * f.maxspd
    f.vy = f.vy / spd * f.maxspd
  end
  
  f.x += f.vx
  f.y += f.vy

  -- update facing direction from actual velocity
  if abs(f.vx) > 0.05 then f.faceleft = f.vx < 0 end

  -- stay_in_box(
  --   f,
  --   roomx - roomw * 4 + 4,
  --   roomy - roomw * 4 + 4,
  --   roomx + roomw * 4 - 5,
  --   roomy + roomw * 4 - 7
  -- )
end

function create_kelp(x, y)
  local k = create_obj(x, y)
  k.name = "kelp"
  k.animt = rnd(0.05)
  k.state = "large"
  k.isfood = true
  k.update = update_kelp
  k.flr = true
  k.eat = function(s)
    s.state = "small"
    s.flr = false
  end
  k.regs = { objs.to_update, objs.to_draw[2], objs.ingr }
  register_to_regs(k)
end

function update_kelp(k)
  k.animt += 0.01
  if t % 500 == 0 then
    if k.state == "small" then
      k.state = "medium"
    elseif k.state == "medium" then
      k.state = "large"
      k.flr = true
    end
  end
end