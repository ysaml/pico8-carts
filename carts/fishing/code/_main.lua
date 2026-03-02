objs = { to_update = {}, to_draw = {}, ingr = {}, en = {} }
for i = 0, 4 do
    objs.to_draw[i] = {}
end

rx, ry, roomx, roomy = 0, 0, 0, 0
tr_tx, tr_ty = 0, 0
has_save, has_world_save = false, false
saved_world_seed = 0
saved_rx, saved_ry = 0, 0
saved_plx, saved_ply = 0, 0
pending_load = false

function clear_save_data()
    dset(0, 0)
    dset(1, 0)
    dset(2, 0)
    dset(3, 0)
    dset(4, 0)
    dset(5, 0)
    dset(7, 0)
    dset(8, 0)
    for i = 16, 34 do
        dset(i, 0)
    end
    has_save, has_world_save = false, false
    saved_world_seed = 0
    saved_rx, saved_ry = 0, 0
    saved_plx, saved_ply = 0, 0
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
        load("fishing/menu")
    end
end

function save_game_meta()
    save_world_state()
    dset(5, 1)
    dset(7, pl.x)
    dset(8, pl.y)
    save_inv()
    dset(0, 1)
    dset(1, world_seed)
    dset(2, 1)
    dset(3, rx)
    dset(4, ry)
    has_save, has_world_save = true, true
    saved_world_seed = world_seed
    saved_rx, saved_ry = rx, ry
    saved_plx, saved_ply = pl.x, pl.y
end

function init_game(is_load)
    init_inv()
    if is_load then load_inv() end
    _tmr_rst()
    -- [opt] reset all obj lists in one pass
    objs.to_update, objs.ingr, objs.en = {}, {}, {}
    for i = 0, 4 do
        objs.to_draw[i] = {}
    end
    load_map_from_file()
    if (is_load and has_world_save) load_world_state()
    rx, ry = flr(WORLD_CHUNKS_X / 2), flr(WORLD_CHUNKS_Y / 2)
    if is_load then
        rx, ry = mid(0, saved_rx, WORLD_CHUNKS_X - 1), mid(0, saved_ry, WORLD_CHUNKS_Y - 1)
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
    if (not is_load) save_game_meta()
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
    pl.x, pl.y = mid(minx, x, maxx), mid(miny, y, maxy)
    return not cmap(pl)
end

_tr_ddx, _tr_ddy = 0, 0
function resolve_transition_spawn()
    if (not pl or not cmap(pl)) then
        return
    end
    local minx, maxx = rx * 128 + 4, rx * 128 + 124
    local miny, maxy = ry * 128 + 4, ry * 128 + 124
    local bx, by = pl.x, pl.y
    local sx, sy = sgn(_tr_ddx), sgn(_tr_ddy)
    local depth, px, py, side, off = 0, 0, 0, 0, 0

    while depth <= 4 do
        px, py = bx - sx * depth * 8, by - sy * depth * 8
        if _try_pl_pos(px, py, minx, maxx, miny, maxy) then
            return
        end
        side = 1
        while side <= 5 do
            off = side * 8
            if sx != 0 then
                if _try_pl_pos(px, py - off, minx, maxx, miny, maxy) then
                    return
                end
                if _try_pl_pos(px, py + off, minx, maxx, miny, maxy) then
                    return
                end
            else
                if _try_pl_pos(px - off, py, minx, maxx, miny, maxy) then
                    return
                end
                if _try_pl_pos(px + off, py, minx, maxx, miny, maxy) then
                    return
                end
            end
            side += 1
        end
        depth += 1
    end

    local bestx, besty, bestd = bx, by, 32767
    for y = miny, maxy, 8 do
        for x = minx, maxx, 8 do
            pl.x, pl.y = x, y
            if not cmap(pl) then
                local d = abs(x - bx) + abs(y - by)
                if d < bestd then
                    bestd, bestx, besty = d, x, y
                end
            end
        end
    end
    pl.x, pl.y = bestx, besty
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
            pl.x = max(pl.x, rx * 128 + 12)
        elseif ddx < 0 then
            pl.x = min(pl.x, rx * 128 + 116)
        end
        if ddy > 0 then
            pl.y = max(pl.y, ry * 128 + 12)
        elseif ddy < 0 then
            pl.y = min(pl.y, ry * 128 + 116)
        end
    end
    game_state = "transition"
    _tr_ddx, _tr_ddy = ddx, ddy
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
    _tmr_upd()
    local f = _upd[game_state]
    if (f) f()
end

camx, camy, shkx, shky, camrx, camry = 0, 0, 0, 0, 0, 0

function draw_playing()
    cls(0)
    xmod, ymod = camx + shkx, camy + shky
    camera(xmod, ymod)
    map(0, 0, 0, 0, WORLD_TILES_W, WORLD_TILES_H)
    local cx, cy = flr(xmod / 16) * 16, flr(ymod / 16) * 16
    for y = 0, 18, 2 do
        for x = 0, 18 do
            local wx, wy = cx + x * 8, cy + y * 8
            p = sin((time() - wx * .01 - wy * .02) * .2)
            if (p < .8) fillp(ˇ) if (p > .5) rectfill(wx, wy, wx + 15, wy + 15, 13)
        end
    end
    fillp()
    draw_objects()
    draw_gui()
    camera()
    -- po(game_state, rx, ry)sxxxxx
    if (inv.open) draw_inv_hud()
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