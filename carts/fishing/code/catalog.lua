catalog_names_raw="gloves,scissors,hammer,net,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,grinder,kiln,pebble,new_item,kelp_wafer"
_catalog_defs_base="hammer,124,T,2,3,stick,2,stone,3|net,123,T,3,1,,1|scissors,121,T,1,2,can,2,stick,2|chest,47,B,-,l,coral_wall|kelp,107,c,kelp_leaf,NaN|cabbage,26,f|can,11,t|coral,88,m|coral_polyp,90,f|kelp_leaf,24,f|paper,9,t|peas,27,f|pebble,20,m|plastic,8,t|shell,14,m|stick,10,t|stone,13,m|coral_wall,58,B,-,c,coral_polyp,3|stone_wall,63,B,-,c,stone,3|wooden_wall,15,B,-,c,stick,3|grinder,125,U,3,stone_wall,1,can,1,stone_wall,1,stone,pebble,1,coral_wall,coral_polyp,1,stone_wall,stone,2|kiln,126,U,1,,1|kelp_wafer,25,f,kelp_leaf,1"
catalog_item_rows_raw="hammer,124,2,,,2,3,|net,123,2,,,3,1,|scissors,121,2,,,1,2,|chest,47,4,,,,,coral_wall|kelp,107,1,c,,,,|cabbage,26,1,f,,,,|can,11,1,t,,,,|coral,88,1,m,,,,|coral_polyp,90,1,f,,,,|kelp_leaf,24,1,f,,,,|paper,9,1,t,,,,|peas,27,1,f,,,,|pebble,20,1,m,,,,|plastic,8,1,t,,,,|shell,14,1,m,,,,|stick,10,1,t,,,,|stone,13,1,m,,,,|coral_wall,58,4,,,,,|stone_wall,63,4,,,,,|wooden_wall,15,4,,,,,|grinder,125,8,u,,,,|kiln,126,8,u,,,,|kelp_wafer,25,1,f,,,,"
catalog_craft_rows_raw="hammer,stick,2|hammer,stone,3|net,,1|scissors,can,2|scissors,stick,2|kelp,kelp_leaf,1|coral_wall,coral_polyp,3|stone_wall,stone,3|wooden_wall,stick,3|grinder,stone_wall,1|grinder,can,1|grinder,stone_wall,1|kiln,,1|kelp_wafer,kelp_leaf,1"
catalog_util_rows_raw="grinder,stone,pebble,1|grinder,coral_wall,coral_polyp,1|grinder,stone_wall,stone,2"
catalog_editor_meta_raw="0:1|1:1|2:1|3:1|4:1|5:1|6:1|7:1|8:1|9:1|10:1|11:1|12:1|13:1|14:1|15:1|16:1|17:1|18:1|19:1|20:1|21:1|22:1"
crop_defs_raw="kelp,"
crop_grow_ticks=200
crop_stage_names=split"small,medium,large"
catalog_names,catalog_ids,catalog_item_rows,_wall_map,_mach_map,_loot_map={},{},{},{},{},{}
crop_defs={}
_catalog_ready=false
function crop_stage(t0,g)return end
function crop_state(t0,d)local s=min(1+flr((t-t0)/d.grow),3)return crop_stage_names[s],s>=3 end
function catalog_rebuild()
 catalog_names=split(catalog_names_raw)
 catalog_ids,_wall_map,_mach_map,_loot_map={},{},{},{}
 catalog_item_rows=split2d(catalog_item_rows_raw)
 crop_defs={}
 for i=1,#catalog_names do catalog_ids[catalog_names[i]]=i end
 for d in all(catalog_item_rows) do
  local f,sp=tonum(d[3])or 0,tonum(d[2])or 0
  local cat=d[4]or""
  if(band(f,4)>0 or cat=="w")_wall_map[sp]=d[1]
  if(cat=="u" or band(f,8)>0)_mach_map[sp]=d[1]
  if(d[8] and d[8]!="")_loot_map[sp]=d[1]
 end
 for r in all(split(crop_defs_raw,"|")) do
  local d=split(r,",")
  local nm=d[1]
  if(nm and nm!="")crop_defs[nm]={grow=crop_grow_ticks,food=false,fruit=d[2]or""}
 end
 _catalog_ready=true
end
function catalog_ensure()if(not _catalog_ready)catalog_rebuild()end
function catalog_export()return{names_raw=catalog_names_raw,defs_raw=_catalog_defs_base,item_rows_raw=catalog_item_rows_raw,craft_rows_raw=catalog_craft_rows_raw,util_rows_raw=catalog_util_rows_raw,crop_defs_raw=crop_defs_raw,crop_grow_ticks=crop_grow_ticks}end
function catalog_import(names_raw,defs_raw,item_rows_raw,craft_rows_raw,util_rows_raw,crop_defs_raw_in,crop_grow_ticks_in)
 if(names_raw)catalog_names_raw=names_raw
 if(defs_raw)_catalog_defs_base=defs_raw
 if(item_rows_raw)catalog_item_rows_raw=item_rows_raw
 if(craft_rows_raw)catalog_craft_rows_raw=craft_rows_raw
 if(util_rows_raw)catalog_util_rows_raw=util_rows_raw
 if(crop_defs_raw_in)crop_defs_raw=crop_defs_raw_in
 if(crop_grow_ticks_in)crop_grow_ticks=crop_grow_ticks_in
 catalog_rebuild()
end
