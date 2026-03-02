

rx, ry, roomx, roomy = 0, 0, 0, 0
tr_tx, tr_ty = 0, 0
has_save, has_world_save = false, false
saved_world_seed = 0
saved_rx, saved_ry = 0, 0
saved_plx, saved_ply = 0, 0
pending_load = false

function clear_save_data()
    for i = 0, 5 do dset(i, 0) end
    dset(7, 0)
    dset(8, 0)
    for i = 16, 34 do dset(i, 0) end
    has_save, has_world_save = false, false
    saved_world_seed, saved_rx, saved_ry, saved_plx, saved_ply = 0, 0, 0, 0, 0
end

function _init()
    poke(0x5f5f, 0x10)
    memset(0x5f70, 0xff, 16)
    cartdata "fishing_save"
    has_world_save = dget(2) == 1
    has_save = dget(0) == 1 and has_world_save
    saved_world_seed = flr(dget(1))
    saved_rx, saved_ry = flr(dget(3)), flr(dget(4))
    if dget(5) == 1 then
        saved_plx, saved_ply = dget(7), dget(8)
    else
        saved_plx, saved_ply = 0, 0
    end
    shake, t = 0, 0
    local action = dget(6)
    dset(6, 0)
    if action == 1 and has_save then
        -- load game (from menu cart)
        init_game(true)
        fade()
    elseif action == 2 then
        -- new game (from menu cart)
        clear_save_data()
        init_game(false)
        fade()
    elseif has_save then
        -- direct launch with existing save: resume
        init_game(true)
        fade()
    else
        -- no save: redirect to menu cart
        load("menu.p8")
    end
    menuitem(1,"main menu", function() 
        save_game_meta()
        load("menu.p8")
    end
    )
end

function save_game_meta()
    save_world_state()
    dset(5, 1)
    dset(7, pl_x)
    dset(8, pl_y)
    save_inv()
    dset(0, 1)
    dset(1, world_seed)
    dset(2, 1)
    dset(3, rx)
    dset(4, ry)
    has_save, has_world_save = true, true
    saved_world_seed = world_seed
    saved_rx, saved_ry = rx, ry
    saved_plx, saved_ply = pl_x, pl_y
end

function init_game(is_load)
    init_inv()
    objs = { to_update={}, ingr={}, en={}, to_draw={} }
    for i = 0, 4 do objs.to_draw[i] = {} end
    load_map_from_file()

    if is_load and has_world_save then load_world_state() end

    rx = flr(WORLD_CHUNKS_X / 2)
    ry = flr(WORLD_CHUNKS_Y / 2)
    if is_load then
        rx = mid(0, saved_rx, WORLD_CHUNKS_X - 1)
        ry = mid(0, saved_ry, WORLD_CHUNKS_Y - 1)
    end

    roomx, roomy = rx * 128 + 64, ry * 128 + 64
    local plx, ply = roomx, roomy
    if is_load and dget(5) == 1 then
        plx = mid(rx * 128 + 4, saved_plx, rx * 128 + 124)
        ply = mid(ry * 128 + 4, saved_ply, ry * 128 + 124)
    end
    camx, camy = roomx - 64, roomy - 64
    shkx, shky, camrx, camry = 0, 0, 0, 0
    inv.open, inv.placing, inv.swap_from, inv.cd = false, false, 0, 0
    pl = create_pl(plx, ply)
    if not is_load then save_game_meta() end
    game_state = "playing"
end

function update_transition()
    local tx, ty = tr_tx, tr_ty
    camx, camy = lerp(tx, camx, .25), lerp(ty, camy, .25)
    if abs(camx - tx) < 1 and abs(camy - ty) < 1 then
        camx, camy = roomx - 64, roomy - 64
        game_state = "playing"
    end
end

local function _try_pl_pos(x, y, minx, maxx, miny, maxy)
    pl_x, pl_y = mid(minx, x, maxx), mid(miny, y, maxy)
    return not cmap(pl)
end

function start_transition(nrx, nry)
    if (game_state == "transition") return
    local ddx, ddy = nrx - rx, nry - ry
    rx, ry = nrx, nry
    roomx, roomy = rx * 128 + 64, ry * 128 + 64
    tr_tx, tr_ty = roomx - 64, roomy - 64
    if pl then
        pl.vx, pl.vy = 0, 0
        if ddx > 0 then
            pl_x = max(pl_x, rx * 128 + 12)
        elseif ddx < 0 then
            pl_x = min(pl_x, rx * 128 + 116)
        end
        if ddy > 0 then
            pl_y = max(pl_y, ry * 128 + 12)
        elseif ddy < 0 then
            pl_y = min(pl_y, ry * 128 + 116)
        end
    end
    game_state = "transition"
    -- if pl then resolve_transition_spawn() end
    save_game_meta()
end

-- [opt] dispatch table: replaces if/elseif chain, O(1) lookup
local _upd = {
    transition = function() update_transition() end,
    playing = function() if (inv) upd_inv() t += 1 end
}
function _update60()
    local uobjs = objs.to_update
    local rx0, rx1 = rx * 128, (rx + 1) * 128
    local ry0, ry1 = ry * 128, (ry + 1) * 128
    for obj in all(uobjs) do
        if obj == pl or obj.always_update then
            obj:update()
        elseif game_state == "playing" and obj.x >= rx0 and obj.x <= rx1 and obj.y >= ry0 and obj.y <= ry1 then
            obj:update()
        end
    end
    if (game_state == "playing") update_camera()
    local f = _upd[game_state]
    if (f) f()
end

camx, camy, shkx, shky, camrx, camry = 0, 0, 0, 0, 0, 0

function draw_playing()
    cls(0)
    xmod, ymod = camx + shkx, camy + shky
    camera(xmod, ymod)
    map(0, 0, 0, 0, WORLD_TILES_W, WORLD_TILES_H)
    for y = 0, 18, 2 do
        for x = 0, 18, 1.2 do
            local wx, wy = flr(xmod / 16) * 16 + x * 8, flr(ymod / 16) * 16 + y * 8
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
    if inv.open then 
        draw_inv_menu() 
    else
        for i=1,5 do
            local ix=1+(i-1)*10
            local s=inv.hb[i]
            rectfill(ix,1,ix+7,8,i==inv.hc and 9 or 5)
            if s then 
                spr_outline(s.spr,ix,1) 
                if(s.n > 1) po(s.n,ix+4,1) 
                if(i==inv.hc) po(s.name)
            end
        end
    end 
    if (inv.placing) po("❎:place 🅾️:cancel")
end

-- [opt] dispatch table for draw: no repeated game_state string compares
local _drw = {
    playing = draw_playing, transition = draw_playing
}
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