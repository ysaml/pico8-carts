_inv_names = split "gloves,scissors,hammer,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,pebble,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest"
_inv_ids = {}
for i = 1, #_inv_names do
    _inv_ids[_inv_names[i]] = i
end
_inv_dirty = false

-- shared slot constructor (used in load_inv + inv_add)
function _mk_slot(nm, d, n) return { name = nm, spr = d.spr, n = n, tool = d.tool, stack = d.stack } end

-- shared read/write loop for save_inv + load_inv
function _rw_slots(sl, off, cnt, w)
    for i = 1, cnt do
        if w then
            local s = sl[i]
            dset(off + i, s and (_inv_ids[s.name] or 0) * 100 + s.n or 0)
        else
            local v = flr(dget(off + i))
            if v > 0 then
                local id, n = flr(v / 100), v % 100 local nm = _inv_names[id]
                if nm and itms[nm] then sl[i] = _mk_slot(nm, itms[nm], n) end
            else
                sl[i] = nil
            end
        end
    end
end

function save_inv()
    _rw_slots(inv.slots, 15, 15, true)
    _rw_slots(inv.cslots, 30, 4, true)
    _inv_dirty = false
end

function load_inv()
    _rw_slots(inv.slots, 15, 15)
    _rw_slots(inv.cslots, 30, 4)
end

function init_inv()
    inv = {
        open = false, slots = {}, cur = 1, cols = 5,
        placing = false, pslot = 0, cd = 0, swap_from = 0,
        cslots = { nil, nil, nil, nil }
    }
    for i = 1, 15 do
        inv.slots[i] = nil
    end
    inv_add("gloves") inv_add("kelp") inv_add("stone")
end
-- tool acts
function _act_col(h)
    local def = itms[h.name]
    if def and def.loot then
        local x, y = h.x, h.y
        h.use(h)
        spawn_ingr(x + rnd '4' - 2, y + rnd '4' - 2, rnd(def.loot == "f" and food or trash), 0)
        create_smoke(x, y, 2) sfx(9)
    else
        collect_item(h)
    end
end

function _act_sci(h)
    local cd = crop_defs[h.name]
    if (not cd) return
    local fruit = cd.fruit
    h.use(h)
    if (fruit) spawn_ingr(h.x, h.y, fruit, 0)
    create_smoke(h.x, h.y, 2)
    sfx(7)
end

function _act_brk(h)
    local def = itms[h.name]
    local x, y = h.x, h.y
    h.use(h)
    if def and def.drops then
        for d in all(def.drops) do
            for i = 1, d[2] do
                spawn_ingr(x + rnd '4' - 2, y + rnd '4' - 2, d[1], 0)
            end
        end
    elseif def and def.loot then
        spawn_ingr(x + rnd '4' - 2, y + rnd '4' - 2, rnd(def.loot == "f" and food or trash), 0)
    end
    create_smoke(x, y, 3)
    sfx(7)
end

function _flt_blk(tgt)
    return function(i) local d = itms[i.name] return d and d.block and d.tgt == tgt end
end

itms = {}
local _a = { _act_col, _act_sci, _act_brk }
local _f = { _flt_blk "crop", function(i) return crop_defs[i.name] and i.can_pick end, _flt_blk "rock" }
-- T=tool:      name,spr,T,filt,act,[ing,n,...]
-- B=block:     name,spr,B,tgt,s/-,c/d/l,arg1,[arg2]
-- P=pickup:    name,spr,P,cat
-- C=craftable: name,spr,C,cat,ing,n
for d in all(split2d("gloves,120,T,1,1,plastic,4,paper,1|scissors,121,T,2,2,can,3|hammer,124,T,3,3,stick,2,pebble,3|"
        .. "kelp,105,B,crop,s,c,kelp_leaf,2|coral,85,B,crop,s,c,coral_polyp,2|stone,13,B,rock,s,d,pebble,3|chest,96,B,rock,-,l,t|"
        .. "kelp_leaf,24,P,f|celery,25,P,f|cabbage,26,P,f|peas,27,P,f|coral_polyp,12,P,f|pebble,20,P,m|plastic,8,P,t|paper,9,P,t|stick,10,P,t|can,11,P,t|shell,14,P,m|"
        .. "wooden_wall,15,C,w,stick,3|stone_wall,16,C,w,pebble,3|coral_wall,17,C,w,coral_polyp,3|shell_wall,18,C,w,shell,3|seaweed_rope,19,C,m,kelp_leaf,3")) do
    local k, s, tp = d[1], d[2], d[3]
    local t = { spr = s }
    if tp == "T" then
        local c = {}
        for i = 6, #d - 1, 2 do
            add(c, { d[i], d[i + 1] })
        end
        t.tool, t.filter, t.act, t.craft = true, _f[d[4]], _a[d[5]], c
    elseif tp == "B" then
        local v, w = d[7], d[8]
        t.block, t.tgt = true, d[4]
        if (d[5] == "s") t.stack = true 
        if d[6] == "c" then
            t.craft = { { v, w } }
        elseif d[6] == "d" then
            t.drops = { { v, w } }
        elseif d[6] == "l" then
            t.loot = v
        end
    elseif tp == "P" then
        t.stack, t.cat, t.pickup = true, d[4], true
    elseif tp == "C" then
        t.stack, t.cat, t.pickup, t.craft = true, d[4], true, { { d[5], d[6] } }
    end
    itms[k] = t
end

food, trash, crafts = {}, {}, {}
for nm, def in pairs(itms) do
    if def.cat == "f" then
        add(food, nm)
    elseif def.cat == "t" then
        add(trash, nm)
    end
    if (def.craft) add(crafts, { inp = def.craft, out = { nm, 1 } })
end

function spr_outline(s, x, y, f)
    all_colors_to(0)
    for dx = -1, 1, 2 do
        spr(s, x + dx, y, 1, 1, f) spr(s, x, y + dx, 1, 1, f)
    end
    all_colors_to()
    spr(s, x, y, 1, 1, f)
end

function inv_tool() return inv.slots[8] end

function get_uslot(i) return i <= 15 and inv.slots[i] or inv.cslots[i - 15] end
function set_uslot(i, v)
    if i <= 15 then
        inv.slots[i] = v
    elseif i <= 19 then
        inv.cslots[i - 15] = v
    end
    _inv_dirty = true
end

function match_craft()
    local have, ht = {}, 0
    for i = 1, 4 do
        local s = inv.cslots[i]
        if s then
            have[s.name] = (have[s.name] or 0) + s.n ht += s.n
        end
    end
    for r in all(crafts) do
        local need, nt = {}, 0
        for q in all(r.inp) do
            need[q[1]] = (need[q[1]] or 0) + q[2] nt += q[2]
        end
        if ht == nt then
            local ok = true
            for nm, cnt in pairs(need) do
                if (have[nm] or 0) ~= cnt then
                    ok = false break
                end
            end
            if (ok) return r
        end
    end
end

function do_craft_from_slots()
    local r = match_craft()
    if not r then
        sfx(10) return
    end
    for q in all(r.inp) do
        local rem = q[2]
        for i = 1, 4 do
            if (rem <= 0) break local s = inv.cslots[i]
            if s and s.name == q[1] then
                local t = min(s.n, rem) s.n -= t rem -= t
                if (s.n <= 0) inv.cslots[i] = nil
            end
        end
    end
    if inv_add(r.out[1], r.out[2]) then sfx(6) else sfx(10) end
end

function inv_add(name, n)
    n = n or 1
    local def = itms[name]
    local rem, sl = n, inv.slots
    if def.stack then
        for i = 1, 15 do
            if (rem <= 0) break 
            if i != 8 then
                local s = sl[i]
                if s and s.name == name then
                    local sp = (def.stack and 9) - s.n
                    if sp > 0 then
                        local a = min(sp, rem) s.n += a rem -= a
                    end
                end
            end
        end
    end
    while rem > 0 do
        local ok = false
        for i = 1, 15 do
            if (rem <= 0) break 
            if i != 8 and not sl[i] then
                local a = min(def.stack and 9 or 1, rem)
                sl[i] = _mk_slot(name, def, a)
                rem -= a ok = true
            end
        end
        if (not ok) return false
    end
    _inv_dirty = true
    return true
end

function inv_rem(i, n)
    local s = inv.slots[i]
    if (not s) return
    s.n -= (n or 1)
    if (s.n <= 0) inv.slots[i] = nil
    _inv_dirty = true
end

function upd_inv()
    if (_inv_dirty) save_inv()
    inv.cd = max(0, inv.cd - 1)
    if btn '4' and btn '5' and inv.cd <= 0 then
        inv.placing, inv.swap_from, inv.open, inv.cd = false, 0, not inv.open, 15 return
    end
    if inv.open then
        upd_inv_menu() return
    end
    if inv.placing then
        upd_inv_place() return
    end
    auto_pickup()
    upd_inv_tool()
end

function upd_inv_menu()
    local ic = inv.cur
    if ic <= 15 then
        local col, row = (ic - 1) % inv.cols, flr((ic - 1) / inv.cols)
        local orow = row
        if btnp '0' then
            col -= 1 
            if (col < 0) col = 4 
        end
        if btnp '1' then
            col += 1 
            if (col > 4) col = 0 
        end
        if  (btnp '2' and row > 0) row -= 1 
        if  (btnp '3' and row < 3) row += 1
        if (inv.cur <= 15) inv.cur = row * inv.cols + col + 1
    else
        if (btnp '0' and ic > 16) inv.cur -= 1 
        if (btnp '1' and ic < 20) inv.cur += 1 
        if btnp '2' then
            local tgt = 11 + (ic - 16)
            inv.cur = min(tgt, 15)
        end
    end

    ic = inv.cur
    if btnp '4' then
        if ic == 20 then
            if inv.swap_from > 0 then inv.swap_from = 0 else do_craft_from_slots() end
        elseif inv.swap_from > 0 then
            local a = inv.swap_from
            if a == ic then
                if ic <= 15 and ic != 8 then
                    local s = inv.slots[ic]
                    if s and not s.tool then
                        inv.placing, inv.pslot, inv.open = true, ic, false
                    end
                end
                inv.swap_from = 0
            else
                local sa, sb = get_uslot(a), get_uslot(ic)
                if ic == 8 and sa and not sa.tool then
                    sfx(10)
                elseif a == 8 and sb and not sb.tool then
                    sfx(10)
                else
                    local mx = (sa and itms[sa.name] and (itms[sa.name].stack and 9)) or 9
                    if sa and sb and sa.name == sb.name and sa.stack then
                        local tot = sa.n + sb.n sb.n = min(tot, mx) set_uslot(ic, sb)
                        local ov = tot - sb.n
                        if ov > 0 then
                            sa.n = ov set_uslot(a, sa)
                        else
                            set_uslot(a, nil)
                        end sfx(6)
                    elseif ic >= 16 and ic <= 19 and sa and sa.n > 1 then
                        if sb == nil then
                            set_uslot(ic, { name = sa.name, spr = sa.spr, n = 1, tool = sa.tool, stack = sa.stack })
                            sa.n -= 1 set_uslot(a, sa) sfx(6)
                        else
                            sfx(10)
                        end
                    else
                        set_uslot(a, sb) set_uslot(ic, sa) sfx(6)
                    end
                end
                inv.swap_from = 0
            end
        else
            local s = get_uslot(ic)
            if (s) inv.swap_from = ic
        end
    end

    if btnp '5' then
        if inv.swap_from > 0 then inv.swap_from = 0 else inv.open = false end
    end
end

function upd_inv_place()
    local fdx, fdy = flr(pl.facedx + .5) * 8, flr(pl.facedy + .5) * 8
    local gx, gy = flr(pl.x / 8) * 8 + fdx, flr(pl.y / 8) * 8 + fdy
    if btnp '4' then
        local s = inv.slots[inv.pslot]
        if s then
            if not item_at_grid(gx + 4, gy + 4) then
                inv_place(s.name, gx + 4, gy + 4)
                inv_rem(inv.pslot) sfx(6)
            else
                sfx(10)
            end
        end
        if (not inv.slots[inv.pslot]) inv.placing = false
    end
    if (btnp '4') inv.placing = false
end

function upd_inv_tool()
    if (not btnp '4' or btn '5') return
    local t = inv_tool()
    if (not t) return
    local def = itms[t.name]
    if def and def.filter then
        local hit = find_tool_target(def.filter)
        if (hit) def.act(hit)
    end
end

function auto_pickup()
    for ingr in all(get_room_objs "ingr") do
        if ingr.can_pick then
            local d = itms[ingr.name]
            if d and d.pickup and dist_sq(pl.x, pl.y, ingr.x, ingr.y) < 24 then
                collect_item(ingr)
            end
        end
    end
end

function find_tool_target(filter)
    local best, bd = nil, 400
    for ingr in all(get_room_objs "ingr") do
        local dx, dy = ingr.x - pl.x, ingr.y - pl.y
        local d = dx * dx + dy * dy
        if d < bd then
            local ok = true
            if (abs(pl.facedx) > .1) ok = ok and dx * pl.facedx > 0 if (abs(pl.facedy) > .1) ok = ok and dy * pl.facedy > 0 if ok and (not filter or filter(ingr)) then best, bd = ingr, d end
        end
    end
    return best
end

function item_at_grid(gx, gy)
    local gx2, gy2 = flr(gx / 8) * 8, flr(gy / 8) * 8
    for ingr in all(get_room_objs "ingr") do
        if (flr(ingr.x / 8) * 8 == gx2 and flr(ingr.y / 8) * 8 == gy2) return true
    end
    return false
end

function collect_item(hit)
    local nm = hit.name
    local cd = crop_defs[nm]
    if (cd and cd.fruit and hit.can_pick) nm = cd.fruit
    if inv_add(nm) then
        create_bubble(hit.x, hit.y)
        del(pl.ingr, hit) del(pl.ingr_nam, hit.name)
        delete_registered(hit)
        sfx(6) return true
    end
    return false
end

function inv_place(name, x, y)
    if crop_defs[name] then
        create_crop(x, y, name)
    else
        local o = spawn_ingr(x, y, name, 0)
        local d = itms[name]
        if o then o.can_pick = not (d and d.block) end
    end
end

function draw_held_tool()
    if (not pl) return
    local tool = inv_tool()
    if (not tool) return
    local def = itms[tool.name]
    spr_outline(tool.spr, pl.faceleft and pl.x + 2 or pl.x - 9, pl.y - 8 + sin(t * .02) * 1.5, pl.faceleft)
    if def and def.filter then
        local hit = find_tool_target(def.filter)
        if (hit) rect(hit.x - 4, hit.y - 4, hit.x + 3, hit.y + 3, blink_col())
    end
end

function draw_place_cursor()
    local fdx, fdy = flr(pl.facedx + .5) * 8, flr(pl.facedy + .5) * 8
    local gx, gy = flr(pl.x / 8) * 8 + fdx, flr(pl.y / 8) * 8 + fdy
    rectfill(gx + 1, gy + 1, gx + 6, gy + 6, 1)
    rect(gx, gy, gx + 7, gy + 7, blink_col())
    local s = inv.slots[inv.pslot]
    if s then
        spr_outline(s.spr, gx, gy) po(s.n, gx + 4, gy + 4)
    end
end

function draw_inv_hud()
    if inv.open then
        draw_inv_menu()
    elseif not inv.placing then
        local tool = inv_tool()
        if tool then
            rectfill(1, 1, 10, 10, 0) spr(tool.spr, 2, 2) po(tool.name, 13, 2)
        end
    end
    if (inv.placing) po("❎:place 🅾️:cancel")
end

function draw_inv_menu()
    local sz, ox, oy, si, sx, sy = 10, 40, 32, nil, 0, 0
    local ic, sf = inv.cur, inv.swap_from
    rectfill(34, 26, 93, 75, 0)
    rect(35, 27, 92, 74, 7)
    local sl = inv.slots
    for i = 1, 15 do
        local c, r = (i - 1) % inv.cols, flr((i - 1) / inv.cols)
        local ix, iy = ox + c * sz, oy + r * sz
        local s = sl[i]
        if (i == 8) rect(ix, iy, ix + 7, iy + 7, 9) 
        if (i == sf) rect(ix - 2, iy - 2, ix + 9, iy + 9, blink_col()) 
        if i == ic then
            rect(ix - 1, iy - 1, ix + 8, iy + 8, 7) si, sx, sy = s, ix, iy
        end
        if s then
            spr_outline(s.spr, ix, iy) if (s.n > 1) po(s.n, ix + 4, iy + 4)
        end
    end
    if si then
        po((si.tool and si.name .. " (tool)" or si.name), sx + 5, sy - 4)
    elseif ic == 8 then
        po("[equip] tool", sx + 5, sy - 4)
    end
    local matched = match_craft()
    for i = 1, 5 do
        local ix, iy, ci = 40 + (i - 1) * 10, 62, i + 15
        local s = inv.cslots[i]
        rect(ix, iy, ix + 7, iy + 7, 5)
        if (ci == sf) rect(ix - 2, iy - 2, ix + 9, iy + 9, blink_col()) 
        if (ci == ic) rect(ix - 1, iy - 1, ix + 8, iy + 8, 7) 
        if s then
            spr_outline(s.spr, ix, iy) if (s.n > 1) po(s.n)
        end
    end
    local mc = matched and 11 or 8
    print("=", 78, 64, mc)
    if matched then
        local od = itms[matched.out[1]]
        if od then
            spr_outline(od.spr, 80, 62) if (matched.out[2] > 1) po(matched.out[2])
        end
    end
    if sf > 0 then
        if sf == ic then
            local s = get_uslot(ic)
            if (s and not s.tool and ic != 8) po("❎:place")
        else
            po("❎:swap 🅾️:back")
        end
    elseif ic == 20 then
        po(matched and "❎" .. matched.out[1] or "no match", nil, nil, mc)
    elseif ic >= 16 then
        local s = inv.cslots[ic - 15] if (s) po(s.name)
    end
end

function blink_col()
    return rnd(split '0,7,6,12,14,15')
end