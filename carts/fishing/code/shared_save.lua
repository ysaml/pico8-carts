-- shared save slot constants
-- cartdata "fishing_save" layout (64 slots 0-63)
-- 0-8: core game state
SAVE_HAS=0       -- 1 if save exists
SAVE_SEED=1      -- world seed
SAVE_WORLD=2     -- 1 if world data saved
SAVE_RX=3        -- room x
SAVE_RY=4        -- room y
SAVE_HAS_POS=5   -- 1 if player pos saved
SAVE_ACTION=6    -- action flag (1=load,2=new)
SAVE_PLX=7       -- player x
SAVE_PLY=8       -- player y
-- 9-12: world gen config
SAVE_WCX=9       -- world chunks x
SAVE_WCY=10      -- world chunks y
SAVE_WLAND=11    -- land pct (unused runtime)
SAVE_WSMOOTH=12  -- smooth passes (unused runtime)
-- 15-25: inventory (off=15, n=10)
SAVE_INV_OFF=15
SAVE_INV_N=10
-- 25-34: craft slots (off=25, n=9)
SAVE_CRAFT_OFF=25
SAVE_CRAFT_N=9
-- 35+: world gen editor persistence
SAVE_WGE=35

-- world size config (defaults, overridable by _load_wg_config)
WORLD_CHUNKS_X=9
WORLD_CHUNKS_Y=9
WORLD_TILES_W=WORLD_CHUNKS_X*16
WORLD_TILES_H=WORLD_CHUNKS_Y*16
world_seed=0

-- load world gen config from cartdata (set by world gen editor)
function _load_wg_config()
 local cx=flr(dget(SAVE_WCX))
 local cy=flr(dget(SAVE_WCY))
 if cx>=1 and cx<=16 and cy>=1 and cy<=16 then
  WORLD_CHUNKS_X=cx
  WORLD_CHUNKS_Y=cy
  WORLD_TILES_W=WORLD_CHUNKS_X*16
  WORLD_TILES_H=WORLD_CHUNKS_Y*16
 end
end

-- clear save slots; if keep_wge is true, preserve slot 35+
function clear_save_slots(keep_wge)
 for i=0,8 do dset(i,0) end
 for i=16,34 do dset(i,0) end
 if not keep_wge then
  for i=35,63 do dset(i,0) end
 end
end
