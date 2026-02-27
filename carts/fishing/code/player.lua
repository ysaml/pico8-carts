psps, muzzle, butarr, dirx, diry = split "8,17,13,29,26,23,5", split "64,65,66,67,68,69", split "1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1", split "0,-1,1, 0,0, -0.65, 0.65,0.65,-0.65", split "0, 0,0,-1,1, -0.65,-0.65,0.65,0.65"

function create_pl(x, y)
    local p = create_obj(x or 64, y or 64)
    p.ingr = {}
    p.ingr_nam = {}
    p.inv = 0
    p.hp = 3
    p.hpmax = 4
    p.dsh = 0
    p.acc = 0.15
    p.throwforce = 0
    p.name = "pl"
    p.state = "idle"
    p.faceleft = true
    p.facedx = 1
    p.facedy = 0
    p.update = update_pl
    p.regs = { objs.to_update, objs.to_draw[2] }
    register_to_regs(p)
    return p
end

function update_pl(p)
    p.animt += 0.01

    if game_state == "transition" then
        return
    end

    -- freeze player when inventory is open
    if inv.open then
        p.vx *= 0.87
        p.vy *= 0.87
        return
    end

    p.inv = max(p.inv - 0.01, 0)

    -- col = collide_objgroup(p, "enemies")
    -- if col and col.attacking then
    --     take_damage(1)
    -- end

    -- if p.ded then
    --     create_explosion(p.x, p.y, 16, 7)
    --     add_shake(16)
    --     delete_registered(p)
    --     pl = nil
    -- end
    -- if p.hp <= 0 then
    --     p.ded = true
    -- end

    local dir = butarr[1 + (btn() & 0b1111)]

    if lastdir!= dir and dir>= 5 then
        p.x = flr(p.x) + 0.5
        p.y = flr(p.y) + 0.5
    end
    p.vx += dirx[dir] * p.acc
    p.vy += diry[dir] * p.acc

    -- store facing direction for anim and shooting
    p.fx = dirx[dir] * p.throwforce
    p.fy = diry[dir] * p.throwforce
    -- track last input direction for tool box
    if dirx[dir] != 0 or diry[dir] != 0 then
      local dx, dy = dirx[dir], diry[dir]
      local l = sqrt(dx*dx+dy*dy)
      p.facedx = dx/l
      p.facedy = dy/l
    end
        -- collision: check tile 8px ahead in facing direction
        local ahead_x = p.x + p.facedx * 8
        local ahead_y = p.y + p.facedy * 8
        if is_solid_tile(ahead_x, ahead_y) then
            p.vx = 0
            p.vy = 0
        else
            p.x += p.vx
            p.y += p.vy
        end

    --    debug="x"..p.x.."y"..p.y
    if btnp(4) and not btn(5) and p.ingr[1] then
        p.ingr[1]:drop()
    end
    local newstate
    if abs(p.vx) > 0.1 or abs(p.vy) > 0.1 then
        newstate = "run"
    else
        newstate = "idle"
    end

    if newstate ~= p.state then
        p.state = newstate
        p.animt = 0
    end
    if abs(p.vx) > 0 then
        p.faceleft = p.vx > 0
    end
    
    -- check room transitions
    local next_rx, next_ry = rx, ry
    if p.x < rx * 128 and rx > world_min_idx then
        next_rx = rx - 1
    elseif p.x > (rx + 1) * 128 and rx < world_max_idx then
        next_rx = rx + 1
    end
    if p.y < ry * 128 and ry > world_min_idx then
        next_ry = ry - 1
    elseif p.y > (ry + 1) * 128 and ry < world_max_idx then
        next_ry = ry + 1
    end
    
    if next_rx != rx or next_ry != ry then
        start_transition(next_rx, next_ry)
    end

    if t%15 == 0 then
        create_bubble(p.x, p.y, 3)
    end
end