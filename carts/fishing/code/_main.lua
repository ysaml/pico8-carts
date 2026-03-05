

rx, ry, roomx, roomy = 0, 0, 0, 0
tr_tx, tr_ty = 0, 0
has_save, has_world_save = false, false
saved_world_seed = 0
saved_rx, saved_ry = 0, 0
saved_plx, saved_ply = 0, 0
pending_load = false

function clear_save_data()
    clear_save_slots(true)
    has_save, has_world_save = false, false
    saved_world_seed, saved_rx, saved_ry, saved_plx, saved_ply = 0, 0, 0, 0, 0
end

function _init()
    poke(0x5f5f, 0x10)
    memset(0x5f70, 0xff, 16)
    cartdata "fishing_save"
    _load_wg_config()
    has_world_save = dget(SAVE_WORLD) == 1
    has_save = dget(SAVE_HAS) == 1 and has_world_save
    saved_world_seed = flr(dget(SAVE_SEED))
    saved_rx, saved_ry = flr(dget(SAVE_RX)), flr(dget(SAVE_RY))
    if dget(SAVE_HAS_POS) == 1 then
        saved_plx, saved_ply = dget(SAVE_PLX), dget(SAVE_PLY)
    else
        saved_plx, saved_ply = 0, 0
    end
    shake, t = 0, 0
    local action = dget(SAVE_ACTION)
    dset(SAVE_ACTION, 0)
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
    menuitem(1,"save & go to main menu", function() 
        save_game_meta()
        load("menu.p8")
    end
    )
end

function save_game_meta()
    save_world_state()
    dset(SAVE_HAS_POS, 1)
    dset(SAVE_PLX, pl_x)
    dset(SAVE_PLY, pl_y)
    save_inv()
    dset(SAVE_HAS, 1)
    dset(SAVE_SEED, world_seed)
    dset(SAVE_WORLD, 1)
    dset(SAVE_RX, rx)
    dset(SAVE_RY, ry)
    has_save, has_world_save = true, true
    saved_world_seed = world_seed
    saved_rx, saved_ry = rx, ry
    saved_plx, saved_ply = pl_x, pl_y
end

function init_game(is_load)
    init_inv()
    objs = { to_update={}, ingr={}, en={}, to_draw={} }
    for i = 0, 4 do objs.to_draw[i] = {} end
    _ru3={objs.to_update,objs.to_draw[3]}
    _ru2i={objs.to_update,objs.to_draw[2],objs.ingr}
    load_map_from_file()

    if is_load and has_world_save then
        load_world_state()
    else
        load_world_state(true)
    end

    rx = flr(WORLD_CHUNKS_X / 2)
    ry = flr(WORLD_CHUNKS_Y / 2)
    if is_load then
        rx = mid(0, saved_rx, WORLD_CHUNKS_X - 1)
        ry = mid(0, saved_ry, WORLD_CHUNKS_Y - 1)
    end

    roomx, roomy = rx * 128 + 64, ry * 128 + 64
    local plx, ply = roomx, roomy
    if is_load and dget(SAVE_HAS_POS) == 1 then
        plx = mid(rx * 128 + 4, saved_plx, rx * 128 + 124)
        ply = mid(ry * 128 + 4, saved_ply, ry * 128 + 124)
    end
    camx, camy = roomx - 64, roomy - 64
    shkx, shky, camrx, camry, anim_info = 0, 0, 0, 0, {}

    for d in all(split2d(
    "pl,idle,.05,32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39|pl,run,.05,48,49,50,51|fish,wander,.05,80,81,82,83,84|kelp,small,.065,104|kelp,medium,.065,109,110,111|kelp,large,.065,105,106,107,108"))do
    if(not anim_info[d[1]])anim_info[d[1]]={dt=d[3]}
    local f={} for i=4,#d do add(f,d[i])end
    anim_info[d[1]][d[2]]=f
    anim_info[d[1]].dt=d[3]
    end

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

    game_state = "transition"
    -- save_game_meta()
end
camx, camy, shkx, shky, camrx, camry = 0, 0, 0, 0, 0, 0
