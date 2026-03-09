

function _init()
    poke(0x5f5f, 0x10)
    memset(0x5f70, 0xff, 16)
    shake, t = 0, 0
    init_game()
    fade()
    menuitem(1,"exit to menu", menu)
end
function menu() 
    fade(0,-100,30) 
    tmr = 30
    while tmr > 0 do 
        tmr -= 1
        _update60()
        _draw()
        flip()
    end 
    cls()
    load("menu.p8") 
end 

function init_game()
    init_inv()
    load_map_from_file()
    objs = { to_update={}, ingr={}, en={}, to_draw={}, trsh={} }
    for i = 0, 4 do objs.to_draw[i] = {} end
    _ru3={objs.to_update,objs.to_draw[3]}

    camx, camy = 0, 0
    shkx, shky, camrx, camry, anim_info = 0, 0, 0, 0, {}

    for d in all(split2d(
    "pl,idle,.05,32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39|pl,run,.05,48,49,50,51|kelp,small,.065,104|kelp,medium,.065,109,110,111|kelp,large,.065,105,106,107,108"))do
    if(not anim_info[d[1]])anim_info[d[1]]={dt=d[3]}
    local f={} for i=4,#d do add(f,d[i])end
    anim_info[d[1]][d[2]]=f
    anim_info[d[1]].dt=d[3]
    end

    inv.open, inv.placing, inv.swap_from, inv.cd = false, false, 0, 0
    pl = create_pl(64, 12)
    game_state = "playing"
end

local _upd={
    playing=function()if(inv)upd_inv()t+=1 end
}


function _update60()
    for obj in all(objs.to_update) do
        obj:update()
    end
    update_camera()
    local f = _upd[game_state]
    if (f) f()
    if t%200==0 and #objs.trsh<36 then
        spawn_o(mid(12,rnd'128',116),mid(12,rnd'128',116),rnd(_spawn_pool))
    end
end

camx, camy, shkx, shky, camrx, camry = 0, 0, 0, 0, 0, 0

function draw_playing()
    cls(0)
    xmod, ymod = camx + shkx, camy + shky
    camera(xmod, ymod)
   pal(15,0)
    map(0, 0, 0, 0, 16, 16)
    for y = 0, 18, 2 do
        for x = 0, 18, 1.2 do
            local wx, wy = x * 8,  y * 8
            p = sin((time() - wx * .01 - wy * .02) * .2)
            if (p < .8) fillp(ˇ) if (p > .5) rectfill(wx, wy, wx + 15, wy + 15, 13)
        end
    end
    fillp()
    draw_objects()
    if inv.placing then
        draw_place_cursor() po("❎:place 🅾️:cancel")
    else
        draw_held_tool()
    end
    camera()
    if (inv.open) draw_inv_menu() 
    if(inv_tool() and not inv.open)po(inv_tool().name)
    if (inv.placing) po("❎:place 🅾️:cancel")
    pal()
end

local _drw={playing=draw_playing}
function _draw()
    local f = _drw[game_state]
    if (f) f()
    if _pf > 0 then
        if _pf == 1 then
            _pi = _pe
        else
            _pi += (_pe - _pi) / _pf
        end
        _pf -= 1
    end
    local pix = 6 + flr(_pi / 20 + .5)
    if pix != 6 then
        for x = 0, 15 do
            pal(x, _shex[sub(_pl[x], pix, pix)], 2)
        end
    else
        pal()
    end
end

_shex = {}
for i = 0, 15 do
    _shex[sub("0123456789abcdef", i + 1, i + 1)] = i
end
_pl = split "00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
for i = 1, #_pl do
    _pl[i - 1] = _pl[i]
end _pl[16] = nil
_pi, _pe, _pf = 0, 0, 0

function fade(from, to, f)
    _pi, _pe, _pf = from or -100, to or 0, f or 30
end