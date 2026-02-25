global = _𝘦𝘯𝘷

class = setmetatable(
{
    new = function(_𝘦𝘯𝘷, tbl)
        tbl = tbl or {}

        setmetatable(
            tbl, {
                __index = _𝘦𝘯𝘷
            }
        )
        init(_𝘦𝘯𝘷, tbl)
        return tbl
    end,

    init = function(_𝘦𝘯𝘷, tbl) end
}, { __index = _𝘦𝘯𝘷 }
)

function eye_shoot()
if #en_bullets > 0 then 
    local eb = en_bullets[1]
    add_shockwave(eb.x + 4, eb.y +4, 0.5, 5, 1)
    del(en_bullets, eb)
end
yield(eye_delay)
start_coroutine(eye_shoot,"eye_shoot")
end

function bullet_cancel() 
freeze,shake=1,3
for b in all(en_bullets) do
    add_shockwave(b.x + 4, b.y +4, 0.8, 5, 1)
    if(#pickups<50 and currentboss==nil)add_random_pickup(b.x + 4, b.y, "mult", 8) 
    del(en_bullets, b)
end
yield(5)
end

function add_bullet(bul, x, y, p)
local b = bul:new({x=x,y=y,p=p,offs=rnd(999)})
b.self = b
sfx(rnd(split"3,1"))
return add(bullets, b)
end

function init_flower_room()
add_leaf_platform()
start_coroutine(slowdown, "slowdown")
shuffle_table(flowers)
shuffle_table(items)
shuffle_table(curs)

if frog then 
    offered_flower={items[1],items[2]}
    frog = false
else 
    offered_flower={rnd()>purity.chance and curs[1] or flowers[1],
        rnd()>purity.chance and curs[2] or flowers[2]
    }
end
add_pickup(32, -85, "flower", offered_flower[1])
add_pickup(90, -85, "flower", offered_flower[2])
add_pickup(60, -110, "flower", skip)
end

function done_picking()
flower_room = false
coroutines["slowdown"] = nil
start_coroutine(speedup, "speedup")
yield(100)
nextwave()
coroutines["picking"..wave-1] = nil
end
