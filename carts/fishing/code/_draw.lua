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

function draw_bubble(s)
  circ(s.x, s.y, s.r, s.c)
end

function draw_objects()
    -- screen bounds for culling
    local sx0, sy0 = xmod - 8, ymod - 8
    local sx1, sy1 = xmod + 136, ymod + 136
    for i = 0, 4 do
        local dobjs = objs.to_draw[i]
        --sorting objects by depth
        for j = 2, #dobjs do
            if dobjs[j - 1].y > dobjs[j].y then
                local k = j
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
                if s.x > sx0 and s.x < sx1 and s.y > sy0 and s.y < sy1 then
                    ovalfill(s.x - 5, s.y - 1, s.x + 4, s.y + 6, 0)
                end
            end
        end        
        for obj in all(dobjs) do
            if obj.x > sx0 and obj.x < sx1 and obj.y > sy0 and obj.y < sy1 then
                obj.draw(obj)
            end
        end
    end
end
function draw_self(s)
    local foo = function(s)
        local sprx = s.x
        local state = s.state or "only"
        local z = s.z or 0
        if (s.shake and s.shake > 0)s.shake -= 1 sprx += sin(t / 7) 
        if s.flash and s.flash > 0 then
            s.flash -= 1
            pal(red_pal)
            draw_anim(sprx, s.y - 1 + z, s.name, state, s.animt, s.faceleft)
        else
            draw_anim(sprx, s.y - 1 + z, s.name, state, s.animt, s.faceleft)
        end
    end
    if s.outline then
        draw_outline(foo, s.c or 0, s)
    end
    foo(s)
    pal()
end

anim_info = {
    pl = {
        idle = split '32, 32, 33, 33, 32, 32, 33, 33, 32, 32, 33, 32, 33, 34, 35, 36, 37, 38, 39',
        run = split '48, 49, 50, 51',
        dt = 0.05
    },
    fish = {
        wander = split'80, 81, 82, 83, 84',
        chase = split'80, 81, 82, 83, 84',
        eat = split'80, 81, 82, 83, 84',
        dt = 0.05
    },
    -- TODO work on the static sprites for different food and junk
    food = {
        static = split '24,25,26,27',
        dt = 100
    },-- 25,26,27
    plastic = 8,
    paper = 9,
    cigarette = 10,
    can = 11,
    kelp = {
        small = split '104',
        medium = split '109,110,111',
        large = split '105,106,107,108',
        dt = 0.065
    }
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

function draw_room(x, y)
    -- x, y is the center of the room
    -- we can just draw the whole 3x3 map, or just the visible part
    -- map(cel_x, cel_y, sx, sy, cel_w, cel_h)
    -- the map is at 0,0 to 47,47
    -- we want to draw the map at world coordinates 0,0
    map(0, 0, 0, 0, 48, 48)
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
 