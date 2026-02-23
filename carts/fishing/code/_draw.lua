blk_pal = split "0,0,0,0,0,0,0,0,0,0,0,0,0,0,0"
red_pal = split "8,8,8,8,8,14,7,14,15,7,7,8,8,14,7"

function draw_gui()
    -- rect(3, 3, 3 + 48, 3 + 10, 7)
    -- line(3, 14, 51, 14, 13)

    -- local x2
    -- if pl then
    --     x2 = 4 + 46 * pl.hp / pl.hpmax
    -- else
    --     x2 = 4
    -- end

    -- rectfill(4, 4, x2, 4 + 8, 2)
    -- line(5, 5, x2 - 1, 5, 8)

    -- local txt
    -- if pl then
    --     txt = pl.hp .. "/" .. pl.hpmax
    -- else
    --     txt = "0/0"
    -- end
    -- po(txt, 3 + 24, 9)

    -- local xx, yy = 127 - 2, 9
    -- if diff > 12 then
    --     txt = "loop - " .. flr(diff - 12)
    -- else
    --     txt = flr(diff / 3) .. " - " .. flr(diff) % 3 .. "/3 - " .. flr(diff * 4) % 4 .. "/4"
    -- end
    -- po(txt, xx, yy, 2)

    if not pl then
        po("game over", 64, 64 - 16)
        if diff > 12 then
            txt = "you were looping, you beat the game!" .. flr((diff - 12) * 4)
        else
            txt = "you got to " .. flr(diff / 3) .. " - " .. flr(diff) % 3 .. "/3 - " .. flr(diff * 4) % 4 .. "/4" .. "!"
        end

        po(txt, 64, 64 + 4 * cos(t))
        if t % 0.2 < 0.15 then
            po("press � to try again ", 64, 64 + 15)
        end
    end
end

function draw_smoke(s)
    circfill(s.x, s.y , s.r, s.c)
end

function draw_explosion(e)
    if e.p < 1 then
        circfill(e.x, e.y, e.r, 7)
    elseif e.p < 3 then
        circfill(e.x, e.y, e.r, 0)
        if e.r > 4 then
            for i = 1, 4 do
                local x = e.x + rndrange(10)
                local y = e.y + rndrange(10)
                local r = rndrange(0.3,0.6) * e.r 
                create_explosion(x, y, r, e.c)
            end
            for i = 0, 2 do
                create_smoke(e.x, e.y, 1, e.r+1)
            end
        end
        delete_registered(e)
    end
    e.p += 1
end
function draw_objects()
    for i = 0, 4 do
        local dobjs = objs.to_draw[i]
        --sorting objects by depth
        for i = 2, #dobjs do
            if dobjs[i - 1].y > dobjs[i].y then
                local k = i
                while k > 1 and dobjs[k - 1].y > dobjs[k].y do
                    local s = dobjs[k]
                    dobjs[k] = dobjs[k - 1]
                    dobjs[k - 1] = s
                    k -= 1
                end
            end
        end
        --actually drawing
        if i == 2 then
            for s in all(dobjs) do
                s.vx *= frx
                s.vy *= frx
                ovalfill(s.x - 5, s.y - 1, s.x + 4, s.y + 6, 0)
            end
        end        
        for obj in all(dobjs) do
            obj.draw(obj)
        end
        for obj in all(dobjs) do
            obj.draw(obj)
        end
    end
end
function draw_self(s)
    local foo = function(s)
        local state = s.state or "only"
        local z = s.z or 0
        draw_anim(s.x, s.y - 1 + z, s.name, state, s.animt, s.faceleft)
    end
    draw_outline(foo, s.c or 0, s)
    foo(s)
end

anim_info = {
    pl = {
        idle = split '32, 32, 33, 33, 32, 32, 33, 33, 32, 32, 33, 32, 33, 34, 35, 36, 37, 38, 39',
        run = split '48, 49, 50, 51',
        dt = 0.05
    },
    fish = {
        wander = split'70, 71, 72, 71',
        chase = split'73, 74, 75, 74',
        eat = split'76, 77',
        dt = 0.1
    },
    -- TODO work on the static sprites for different food and junk
    food = 24,-- 25,26,27
    trash = 8 -- 9, 10, 11
}

function draw_anim(x, y, char, state, t, xflip)
    local s,dt
    if type(anim_info[char])=='number' then 
        s={anim_info[char]} 
        dt=0
    else
        s=anim_info[char][state]
        dt=anim_info[char].dt
    end
    local spri = s[flr(t / dt) % #s + 1]
    local wid = s.width or 1
    local hei = s.height or 1
    local xflip = xflip or false
    spr(spri, x - wid * 4, y - hei * 4, wid, hei, xflip)
end

function animt_to_step(animt, char, state)
    local state = state or "only"
    return flr(animt / anim_info[char].dt) % #anim_info[char]-1
end

function anim_get_steps(char, state)
    local state = state or "only"
    return #anim_info[char]-1
end

function draw_room(x, y)
    local ax = x - roomw * 4
    local ay = y - roomw * 4

    -- rectfill(ax - 7, ay - 11, ax + roomw * 8 - 1 + 7, ay + roomw * 8 - 1 + 2, 0)

    local mx = flr(ax / 8)
    local my = flr(ay / 8)
    local rx = mx * 8 - ax
    local ry = my * 8 - ay

        for x = 0, roomw do
            for y = 0, roomw do
                local s = mget((mx + x) % 32, (my + y) % 32)
                local sx = s % 16 * 8
                local sy = flr(s / 16) * 8

                local xx = ax + x * 8 + rx
                local yy = ay + y * 8 + ry
                local xw, yh = 8, 8

                if x == 0 then
                    local oxx = xx
                    xx = max(xx, ax)
                    xw -= xx - oxx
                    sx += xx - oxx
                end
                if y == 0 then
                    local oyy = yy
                    yy = max(yy, ay)
                    yh -= yy - oyy
                    sy += yy - oyy
                end
                if x == roomw then
                    local xx2 = min(xx + 8, ax + roomw * 8)
                    xw = xx2 - xx
                end
                if y == roomw or y == roomw - 1 then
                    local yy2 = min(yy + 8, ay + roomw * 8 - 4)
                    yh = yy2 - yy
                end
                sspr(sx, sy, xw, yh, xx, yy)
            end
        end
end
fish_anim = {
    dt = 0.1,
    wander = split'70,71,72,71',
    chase = split'73,74,75,74',
    eat = split'76,77',
}

function draw_fish(f)
    local state = f.state or "wander"
    local anim = fish_anim[state]
    local frame = flr(f.animt / fish_anim.dt) % #anim + 1
    local sprite = anim[frame]
    
    -- bobbing animation
    local bob_speed = state == "eat" and 0.3 or 0.15
    local bob = sin(f.animt * bob_speed) * 2
    
    local x = f.x
    local y = f.y - 1 + bob
    local fl = f.faceleft or false
    
    local function render(_)
        spr(sprite, x - 4, y - 4, 1, 1, fl)
    end
    draw_outline(render, f.c or 0, f)
    render(f)
end

function draw_outline(draw, c, arg)
    all_colors_to(c)
    camera(xmod - 1, ymod)
    draw(arg)
    camera(xmod + 1, ymod)
    draw(arg)
    camera(xmod, ymod - 1)
    draw(arg)
    camera(xmod, ymod + 1)
    draw(arg)
    camera(xmod, ymod)
    all_colors_to()
 end
 