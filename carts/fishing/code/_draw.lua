red_pal=split"8,8,8,8,8,14,7,14,15,7,7,8,8,14,7"

function draw_gui()
    if inv then
        if inv.placing then draw_place_cursor() return end
        draw_held_tool()
    end
end

function draw_smoke(s)
    circfill(s.x,s.y,s.r,s.c)
end

function draw_explosion(e)
    if e.p<1 then
        circfill(e.x,e.y,e.r,7)
    elseif e.p<3 then
        circfill(e.x,e.y,e.r,0)
        if e.r>4 then
            for i=1,4 do
                local x=e.x+rndrange(10)
                local y=e.y+rndrange(10)
                create_explosion(x,y,rndrange(0.3,0.6)*e.r,e.c)
            end
            for i=0,2 do create_smoke(e.x,e.y,1,e.r+1) end
        end
        delete_registered(e)
    end
    e.p+=1
end

function draw_bubble(s)
  circ(s.x,s.y,s.r,s.c)
end

function draw_objects()
    local sx0,sy0=xmod-8,ymod-8
    local sx1,sy1=xmod+136,ymod+136
    for i=0,4 do
        local dobjs=objs.to_draw[i]
        for j=2,#dobjs do
            if dobjs[j-1].y>dobjs[j].y then
                local k=j
                while k>1 and dobjs[k-1].y>dobjs[k].y do
                    local s=dobjs[k]
                    dobjs[k]=dobjs[k-1]
                    dobjs[k-1]=s
                    k-=1
                end
            end
        end
        if i==2 then
            for s in all(dobjs) do
                s.vx*=0.87
                s.vy*=0.87
                if s.x>sx0 and s.x<sx1 and s.y>sy0 and s.y<sy1 then
                    ovalfill(s.x-4,s.y-1,s.x+3,s.y+6,0)
                end
            end
        end
        for obj in all(dobjs) do
            if obj.x>sx0 and obj.x<sx1 and obj.y>sy0 and obj.y<sy1 then
                obj.draw(obj)
            end
        end
    end
end

-- hoisted draw body for draw_self (saves local function overhead)
function _dsb(s)
    local sprx,state,z=s.x,s.state or "only",s.z or 0
    if s.shake and s.shake>0 then s.shake-=1 sprx+=sin(t/7) end
    if s.flash and s.flash>0 then s.flash-=1 pal(red_pal) end
    draw_anim(sprx,s.y-1+z,s.name,state,s.animt,s.faceleft)
end
function draw_self(s)
    if(s.outline)draw_outline(_dsb,s.c or 0,s)
    _dsb(s)
    pal()
end

anim_info={
    pl={
        idle=split'32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39',
        run=split'48,49,50,51',
        dt=0.05
    },
    fish={
        wander=split'80,81,82,83,84',
        chase=split'80,81,82,83,84',
        eat=split'80,81,82,83,84',
        dt=0.05
    },
    kelp={
        small=split'104',
        medium=split'109,110,111',
        large=split'105,106,107,108',
        dt=0.065
    }
}

function draw_anim(x,y,char,state,t,xflip)
    local s,dt
    local ai=anim_info[char]
    if ai then
        s=ai[state] or ai
        dt=ai.dt or 1
    else
        s={itms[char] and itms[char].spr or 0}
        dt=1
    end
    local spri=s[flr(t/dt)%#s+1]
    local wid=s.width or 1
    local hei=s.height or 1
    spr(spri,x-wid*4,y-hei*4,wid,hei,xflip or false)
end

function draw_outline(draw,c,arg)
    all_colors_to(c)
    camera(xmod-1,ymod)
    draw(arg)
    camera(xmod+1,ymod)
    draw(arg)
    camera(xmod,ymod-1)
    draw(arg)
    camera(xmod,ymod+1)
    draw(arg)
    camera(xmod,ymod)
    all_colors_to()
end
