catalog_names_raw="gloves,scissors,hammer,net,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,grinder,kiln,pebble,new_item,kelp_wafer,fish_1,fish_2,fish_3,fish_4,fish_5,fish_6,fish_7,fish_8,wood_wall,trashbin,seagrass,seagrass_leaf,driftwood,oil_drum,urchin,urchin_roe,clam,clam_meat,pearl,anemone,anemone_petal,sea_glass,fertilizer,fish_food,fish_treat,watering_wand,scrub_brush,cookpot,composter,filter_tank,fish_pen,sea_stew,kelp_noodles,roe_cake,bin,fish_9,fish_dead,bubble_wand,compost_bin,kelp_block,kelp_seed"
_catalog_defs_base="hammer,124,T,2,3,stick,2,stone,3|net,123,T,3,1|scissors,121,T,1,2,can,2,stick,2|chest,45,B,-,l,coral_wall|kelp_seed,27,c,kelp_leaf,1|can,11,t|coral,93,m|coral_polyp,95,f|kelp_leaf,24,f|paper,9,t|plastic,8,t|shell,14,m|stick,10,t|stone,13,m|coral_wall,58,B,s,c,coral,3|stone_wall,62,B,s,c,stone,3|wood_wall,61,B,s,c,stick,3|grinder,125,U,2,stone_wall,3,can,1,coral_wall,coral_polyp,2,stone_wall,stone,2|bin,127,B,-,l,t|kelp_wafer,25,f,kelp_leaf,4|fish_1,80,m|fish_2,81,m|fish_3,82,m|fish_4,83,m|fish_5,84,m|fish_6,85,m|fish_7,86,m|fish_8,97,m|urchin,40,m|urchin_roe,31,f|anemone,111,c,anemone_petal,1|anemone_petal,34,f|fertilizer,27,f|bubble_wand,122,T,1,2,stick,2,shell,1|cookpot,126,U,2,stone_wall,1,shell,3,kelp_leaf,kelp_wafer,1|compost_bin,100,U,1,wood_wall,1,kelp_leaf,fertilizer,1,fish_dead,fertilizer,1|fish_dead,96,m|kelp_block,60,B,s,c,kelp_leaf,3"
catalog_item_rows_raw="hammer,124,2,,,2,3,,tools,|net,123,2,,,3,1,,tools,|scissors,121,2,,,1,2,,tools,|chest,45,4,w,,,,coral_wall,farming,|kelp_seed,27,1,c,,,,,farming,|can,11,1,t,,,,,tools,1|coral,93,1,m,,,,,machines,1|coral_polyp,95,1,f,,,,,farming,|kelp_leaf,24,1,f,,,,,farming,1|paper,9,1,t,,,,,tools,1|plastic,8,1,t,,,,,tools,1|shell,14,1,m,,,,,machines,1|stick,10,1,t,,,,,tools,1|stone,13,1,m,,,,,machines,1|coral_wall,58,5,w,,,,,farming,|stone_wall,62,5,w,,,,,farming,|wood_wall,61,5,w,,,,,farming,|grinder,125,8,u,,,,,machines,|bin,127,4,w,,,,t,farming,|kelp_wafer,25,1,f,,,,,farming,|fish_1,80,1,m,,,,,farming,|fish_2,81,1,m,,,,,farming,|fish_3,82,1,m,,,,,farming,|fish_4,83,1,m,,,,,farming,|fish_5,84,1,m,,,,,farming,|fish_6,85,1,m,,,,,farming,|fish_7,86,1,m,,,,,farming,|fish_8,97,1,m,,,,,farming,|urchin,40,1,m,,,,,farming,1|urchin_roe,31,1,f,,,,,farming,|anemone,111,1,c,,,,,farming,|anemone_petal,34,1,f,,,,,farming,|fertilizer,27,1,f,,,,,farming,|bubble_wand,122,2,,,1,2,,tools,|cookpot,126,8,u,,,,,machines,|compost_bin,100,8,u,,,,,machines,|fish_dead,96,1,m,,,,,farming,|kelp_block,60,5,w,,,,,farming,"
catalog_craft_rows_raw="hammer,stick,2|hammer,stone,3|scissors,can,2|scissors,stick,2|chest,wood_wall,3|coral_wall,coral,3|stone_wall,stone,3|wood_wall,stick,3|grinder,stone_wall,3|grinder,can,1|bin,can,3|bin,wood_wall,1|kelp_wafer,kelp_leaf,4|bubble_wand,stick,2|bubble_wand,shell,1|cookpot,stone_wall,1|cookpot,shell,3|compost_bin,wood_wall,1|kelp_block,kelp_leaf,3"
catalog_util_rows_raw="grinder,coral_wall,coral_polyp,2|grinder,stone_wall,stone,2|cookpot,kelp_leaf,kelp_wafer,1|compost_bin,kelp_leaf,fertilizer,1|compost_bin,fish_dead,fertilizer,1"
catalog_editor_meta_raw="0:1|1:1|2:1|3:1|4:1|5:1|6:1|7:1|8:1|9:1|10:1|11:1|12:1|13:1|14:1|15:1|16:1|17:1|18:1|19:1|20:1|21:1|22:1|23:1|24:1|25:1|26:1|27:1|28:1|29:1|30:1|31:1|32:1|33:1|34:1|35:1|36:1|37:1"
crop_stage_names=split"small,medium,large"
_wall_map,_mach_map,_loot_map,_spawn_pool={},{},{},{}
crop_defs={}
_catalog_ready=false
function catalog_rebuild()
 local wm,mm,lm,tp,cd={},{},{},{},{}
 for d in all(split2d(catalog_item_rows_raw)) do
  local n,f,s,c,g=d[1],tonum(d[3])or 0,tonum(d[2])or 0,d[4]or"",d[10]or""
  if(band(f,4)>0 or c=="w")wm[s]=n
  if(c=="u" or band(f,8)>0)mm[s]=n
  if((d[8]or"")!="")lm[s]=n
  if(g==1 or g=="1")add(tp,n)
 end
 for r in all(split(_catalog_defs_base,"|")) do
  local d=split(r,",")
  if(d[3]=="c")cd[d[1]]={fruit=d[4]or""}
 end
 _wall_map,_mach_map,_loot_map,_spawn_pool,crop_defs=wm,mm,lm,tp,cd
 _catalog_ready=true
end
function catalog_ensure()if(not _catalog_ready)catalog_rebuild()end
function catalog_export()return{names_raw=catalog_names_raw,defs_raw=_catalog_defs_base,item_rows_raw=catalog_item_rows_raw,craft_rows_raw=catalog_craft_rows_raw,util_rows_raw=catalog_util_rows_raw}end
function catalog_import(names_raw,defs_raw,item_rows_raw,craft_rows_raw,util_rows_raw)
 catalog_names_raw=names_raw or catalog_names_raw
 _catalog_defs_base=defs_raw or _catalog_defs_base
 catalog_item_rows_raw=item_rows_raw or catalog_item_rows_raw
 catalog_craft_rows_raw=craft_rows_raw or catalog_craft_rows_raw
 catalog_util_rows_raw=util_rows_raw or catalog_util_rows_raw
 catalog_rebuild()
end
