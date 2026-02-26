function create_obj(x, y)
  return {
    x=x or 0, y=y or 0,
    vx=0, vy=0,
    w=4, h=4,
    z=0, c=0, 
    animt = rnd(1),
    faceleft=false,
    draw=draw_self,
    health=0,
    outline=true,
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
    always_update = true,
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
    always_update = true,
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
    always_update = true,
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
    always_update = true,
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

function nxt_ord()
  local ingr_in_room = #get_objs_in_room("ingr", rx, ry)
  if ingr_in_room < 5 then
     spawn_ingr(rx * 128 + rndrange(16, 112), ry * 128 + rndrange(16, 112), rnd(food))
  end
  yield(rndrange(120, 240))
  if rnd() < 0.5 then
    spawn_ingr(rx * 128 + rndrange(16, 112), ry * 128 + rndrange(16, 112), rnd(trash))
  end
  yield(rndrange(120, 240))
  nxt_ord()
end
trash = split'plastic,paper,cigarette,can'
food = split 'kelp_leaf,celery,cabbage,peas'
function spawn_ingr(x, y, ingr, z)
  local s = create_obj(x , y)
  s.z = z or -65
  s.vz = 0.8
  s.ang = 0
  s.buffer = -1
  s.name = ingr
  s.state = "static"
  s.isfood = food[ingr] ~= nil
  s.flr = false
  s.always_update = true
  s.update = upd_ingr
  s.eat = function(s)
    delete_registered(s)
  end
  s.drop = function(s)
    sfx(4)
    s.vx, s.vy, s.buffer = pl.fx, pl.fy, 1
    s.flw, s.drp, s.bot = false, true, nil
    del(pl.ingr, s)
    del(pl.ingr_nam, s.name)
    -- rebuild the stack links
    pl.top = pl.ingr[#pl.ingr]
    local prev = pl
    for i, item in ipairs(pl.ingr) do
      item.bot = prev
      prev = item
    end
    update_room_membership(s)  -- in case it was dropped in a different room
    create_explosion(s.x, s.y, 5)
  end
  s.regs = { objs.to_update, objs.to_draw[2], objs.ingr }
  register_to_regs(s)
  add_to_room(s)  -- track in room spatial partition
end
function upd_ingr(s)
  if s.animt < 300 and s.flr and s.isfood then
     s.animt += 0.5
  end
  if not s.flr then
    if s.z >= 0 then
      s.flr = true
      create_explosion(s.x, s.y, 5)
    end
    s.vx = sin(t /60 ) * rnd(0.5)
    s.z += s.vz
    s.x += s.vx
  else
    s.z = abs(sin(t / 128 + s.animt)) * 1.5
  end
  s.x += s.vx
  s.y += s.vy
  -- check if object moved to a different room
end

function create_fish(x, y)
  local f = create_obj(x, y)
  -- compress static data into a few lines
  f.w,f.acc,f.maxspd,f.name,f.state = 6,0.2,1,"fish","wander"
  f.target_x,f.target_y,f.hunger = x,y,0
  -- use a simple 'kill' method that reuses global functions
  f.eaten = function(s) 
    s.hunger += 1 
  end
  f.kill = function(s) 
    create_explosion(s.x, s.y, 12)
    delete_registered(s)
    sfx(8) 
  end
  f.update,f.regs = update_fish,{objs.to_update, objs.to_draw[2], objs.en}
  register_to_regs(f)
end

function update_fish(f)
  -- 1. update stats (shorthand)
  f.animt += 0.01
  f.hunger -= 0.01
  if (f.hunger < 0) f.hungry = true
  if (f.hunger > 5) f.hungry = false

  -- 2. poison effect (simplified)
  if f.poison then
    f.c,f.poison_timer = 11,f.poison_timer-1
    if(f.poison_timer <= 0) f.poison,f.c = false,0
  end

  -- 3. find food (only if hungry)
  local tar, d_sq, near_d = nil, 0, 10000
  if f.hungry then
    for i in all(get_objs_in_room("ingr", rx, ry)) do
      if i.flr and not i.flw then
        d_sq = dist_sq(f.x, f.y, i.x, i.y)
        if d_sq < near_d then tar,near_d = i,d_sq end
      end
    end
  end

  -- 4. state machine (using if/elseif to save CPU)
  local s = f.state
  if s == "wander" then
    if dist_sq(f.x, f.y, f.target_x, f.target_y) < 9 then
      f.target_x, f.target_y = rx*128+rnd(128), ry*128+rnd(128)
    end
    move_to(f, f.target_x, f.target_y, 0.7)
    if(tar and near_d < 900) f.state,f.target,f.wander_timer = "chase",tar,100

  elseif s == "chase" then
    if tar and near_d < 1600 then
      if near_d < 22 then
        if(t%20==0) sfx(7) f.target.shake,f.target.flash = 100,20
        f.wander_timer -= 1
        if(f.wander_timer <= 0) f.state = "eat"
      else
        move_to(f, tar.x, tar.y, 1)
      end
    else
      f.state,f.target = "wander",nil
    end

  elseif s == "eat" then
    local t=f.target
    if t.isfood then
      for i=1,3 do create_smoke(f.x,f.y,rnd(2)+2,14) end
    else
      f.poison,f.poison_timer = true,50
      create_explosion(f.x,f.y,8,3)
    end
    
    if(t.flw) del(pl.ingr,t) del(pl.ingr_nam,t.name)
    f:eaten(f)
    t.eat(t)
    f.target,f.state,f.wander_timer = nil,"wander",rnd(60)+60
  end

  -- 5. physicals (pre-calculated friction)
  f.vx,f.vy = f.vx*0.85, f.vy*0.85
  f.x,f.y = f.x+f.vx, f.y+f.vy
  if(abs(f.vx) > 0.05) f.faceleft = f.vx < 0
end

-- helper function to save tokens in the main loop
function move_to(f,tx,ty,mult)
  local a = atan2(tx-f.x, ty-f.y)
  f.vx += cos(a) * f.acc * mult
  f.vy += sin(a) * f.acc * mult
end

function create_kelp(x, y)
  local k = create_obj(x, y)
  k.name = "kelp"
  k.state = "large"
  k.isfood = true
  k.flr = true
  k.outline = true
  k.draw = draw_self
  k.update = update_kelp
  k.life = 0
  k.eat = function(s)
    s.state = "small"
    s.flr = false
  end
  k.regs = { objs.to_update, objs.to_draw[2], objs.ingr }
  register_to_regs(k)
  add_to_room(k)  -- track in room spatial partition
end

function update_kelp(k)
  k.animt += 0.01
  k.life += 1
  -- stagger regrowth check per-kelp using animt offset
  if k.life % 2000 == 0 and k.state != "large" then
    if k.state == "small" then
      k.state = "medium"
    elseif k.state == "medium" then
      k.state = "large"
      k.flr = true
    end
  end
end

function update_outside_room()
  if t % 1000 == 0 then
    for f in all(objs.en) do
      local fish_room_x = flr(f.x / 128)
      local fish_room_y = flr(f.y / 128)
      if fish_room_x != rx or fish_room_y != ry then
        f.hunger -= 2
        if f.hunger <= 0 then
          -- find nearby kelp in its room
          local room_ingrs = get_objs_in_room("ingr", fish_room_x, fish_room_y)
          local nearest_kelp = nil
          local nearest_dist = 10000
          for ingr in all(room_ingrs) do
            if ingr.name == "kelp" and ingr.flr then
              local dist = dist_sq(f.x, f.y, ingr.x, ingr.y)
              if dist < nearest_dist then
                nearest_kelp = ingr
                nearest_dist = dist
              end
            end
          end
          if nearest_kelp then
            -- eat the kelp
            nearest_kelp.eat(nearest_kelp)
            -- move fish to kelp
            f.x = nearest_kelp.x
            f.y = nearest_kelp.y
            f.eaten(f)
          end
        end
      end
    end
  end
  
  if t % 500 == 0 then
    for f in all(objs.en) do
      local fish_room_x = flr(f.x / 128)
      local fish_room_y = flr(f.y / 128)
      if fish_room_x != rx or fish_room_y != ry then
        -- move to random position in its room
        f.x = fish_room_x * 128 + rnd(128)
        f.y = fish_room_y * 128 + rnd(128)
      end
    end
  end
end