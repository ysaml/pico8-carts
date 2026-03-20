catalog_names_raw="scissors,hammer,net,kelp_leaf,plastic,paper,stick,can,coral,coral_polyp,stone,shell,stone_wall,coral_wall,shell_wall,chest,kelp_wafer,fish_1,fish_2,fish_3,fish_4,fish_5,fish_6,fish_7,fish_8,wood_wall,trashbin,urchin,urchin_roe,kelp_block,kelp_seed,planter,lantern,shelf,glove,kelp_rope,plastic_paste,alloy_dust,paper_ash,dried_kelp,plastic_chips,dead_fish,kelp_floor,stone_floor,wood_floor,shell_floor,coral_floor,fish_9,fish_10,fish_11,fish_12,fish_13,planter_pellet"
_catalog_defs_base="scissors,121,T,1,2,can,2,stick,1|hammer,124,T,2,3,stick,1,stone,3,plastic_paste,1|net,123,T,3,1,stick,1,plastic,2,kelp_rope,1|glove,120,T,1,2,shell,2,plastic_paste,2,kelp_rope,2|chest,45,B,-,l,coral_wall|kelp_seed,27,c,kelp_leaf,1|can,11,t|coral,93,m|coral_polyp,95,f|kelp_leaf,24,f|paper,9,t|plastic,8,t|shell,14,m|stick,10,t|stone,13,m|kelp_rope,44,m,kelp_leaf,2|shelf,56,B,s,l,seaweed_rope|trashbin,127,B,-,l,t|wood_wall,61,B,s,c,stick,3|stone_wall,62,B,s,c,stone,3|coral_wall,58,B,s,c,coral,3|shell_wall,59,B,s,c,shell,3|kelp_block,60,B,s,c,kelp_leaf,3|lantern,57,B,s,c,stick,2,paper,2,paper_ash,1,plastic_paste,1|kelp_wafer,25,f,kelp_leaf,2|treat,28,f,kelp_wafer,1,urchin_roe,1|fish_1,80,m|fish_2,81,m|fish_3,82,m|fish_4,83,m|fish_5,84,m|fish_6,85,m|fish_7,86,m|fish_8,87,m|urchin,40,m|urchin_roe,41,f|planter,43,U,3,shelf,1,kelp_block,1,plastic,1|dead_fish,96,m|plastic_paste,112,m|alloy_dust,115,m|paper_ash,117,m|dried_kelp,26,f|plastic_chips,113,m|wood_floor,99,B,-,c|stone_floor,98,B,-,c|coral_floor,118,B,-,c|shell_floor,100,B,-,c|kelp_floor,97,B,-,c|planter_pellet,31,m|fish_9,88,m|fish_10,89,m|fish_11,90,m|fish_12,91,m|fish_13,92,m"
catalog_item_rows_raw="scissors,121,2,,,1,2,,tools,|hammer,124,2,,,2,3,,tools,|net,123,2,,,3,1,,tools,|glove,120,2,,,1,2,,tools,|chest,45,4,w,,,,coral_wall,furniture,|kelp_seed,27,1,c,,,,,farming,|can,11,1,t,,,,,tools,1|coral,93,1,m,,,,,farming,1|coral_polyp,95,1,f,,,,,farming,|kelp_leaf,24,1,f,,,,,farming,1|paper,9,1,t,,,,,tools,1|plastic,8,1,t,,,,,tools,1|shell,14,1,m,,,,,farming,1|stick,10,1,t,,,,,tools,1|stone,13,1,m,,,,,farming,1|kelp_rope,44,1,m,,,,,farming,|shelf,56,5,w,,,,seaweed_rope,furniture,|trashbin,127,4,w,,,,t,furniture,|wood_wall,61,5,w,,,,,furniture,|stone_wall,62,5,w,,,,,furniture,|coral_wall,58,5,w,,,,,furniture,|shell_wall,59,5,w,,,,,furniture,|kelp_block,60,5,w,,,,,furniture,|lantern,57,5,w,,,,,furniture,|kelp_wafer,25,1,f,,,,,farming,|treat,28,1,f,,,,,farming,|fish_1,80,1,m,,,,,farming,|fish_2,81,1,m,,,,,farming,|fish_3,82,1,m,,,,,farming,|fish_4,83,1,m,,,,,farming,|fish_5,84,1,m,,,,,farming,|fish_6,85,1,m,|||farming,|fish_7,86,1,m,|||farming,|fish_8,87,1,m,|||farming,|urchin,40,1,m,|||farming,1|urchin_roe,41,1,f,|||farming,|planter,43,5,w,|||furniture,|dead_fish,96,1,m,|||farming,|plastic_paste,112,1,m,|||farming,|alloy_dust,115,1,m,|||farming,|paper_ash,117,1,m,|||farming,|dried_kelp,26,1,f,|||farming,|plastic_chips,113,1,m,|||farming,|wood_floor,99,4,w,|||farming,|stone_floor,98,4,w,|||farming,|coral_floor,118,4,w,|||farming,|shell_floor,100,4,w,|||farming,|kelp_floor,97,4,w,|||farming,|planter_pellet,31,1,m,|||farming,|fish_9,88,1,m,|||farming,|fish_10,89,1,m,|||farming,|fish_11,90,1,m,|||farming,|fish_12,91,1,m,|||farming,|fish_13,92,1,m,|||farming,"
crop_stage_names=split"small,medium,large,large,large,large,large,large"
_wall_map,_loot_map,_spawn_pool={},{},{}
crop_defs={}
_catalog_ready=false
function catalog_rebuild()
 local wm,lm,tp,cd={},{},{},{}
 for d in all(split2d(catalog_item_rows_raw)) do
  local n,f,s,g=d[1],tonum(d[3])or 0,tonum(d[2])or 0,d[10]or""
  if(band(f,4)>0)wm[s]=n
  if((d[8]or"")!="")lm[s]=n
  if(g==1 or g=="1")add(tp,n)
 end
 for r in all(split(_catalog_defs_base,"|")) do
  local d=split(r,",")
  if(d[3]=="c")cd[d[1]]={fruit=d[4]or""}
 end
 _wall_map,_loot_map,_spawn_pool,crop_defs=wm,lm,tp,cd
 _catalog_ready=true
end
function catalog_ensure()if(not _catalog_ready)catalog_rebuild()end
function catalog_export()return{names_raw=catalog_names_raw,defs_raw=_catalog_defs_base,item_rows_raw=catalog_item_rows_raw}end
function catalog_import(names_raw,defs_raw,item_rows_raw)
 catalog_names_raw=names_raw or catalog_names_raw
 _catalog_defs_base=defs_raw or _catalog_defs_base
 catalog_item_rows_raw=item_rows_raw or catalog_item_rows_raw
 catalog_rebuild()
end
