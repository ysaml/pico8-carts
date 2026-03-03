catalog_names_raw="gloves,scissors,hammer,net,kelp,kelp_leaf,celery,cabbage,peas,plastic,paper,stick,can,coral,coral_polyp,stone,pebble,shell,wooden_wall,stone_wall,coral_wall,shell_wall,seaweed_rope,chest,grinder,kiln"
catalog_defs_raw="scissors,121,T,1,2,can,3|hammer,124,T,2,3,stick,2,pebble,3|net,123,T,3,1,stick,1,seaweed_rope,1|kelp,105,B,crop,s,c,kelp_leaf,2|coral,85,P,m|stone,13,P,m|chest,96,B,rock,-,l,t|kelp_leaf,24,P,f|celery,25,P,f|cabbage,26,P,f|peas,27,P,f|coral_polyp,12,P,f|pebble,20,P,m|plastic,8,P,t|paper,9,P,t|stick,10,P,t|can,11,P,t|shell,14,P,m|wooden_wall,15,C,w,stick,3|stone_wall,63,C,w,stone,3|coral_wall,17,C,w,coral_polyp,3|shell_wall,18,C,w,shell,3|seaweed_rope,19,C,m,kelp_leaf,3|grinder,125,U,stone,3,stone,pebble,1|kiln,126,U,pebble,3,plastic,coral_polyp,1"

crop_defs={kelp={grow=200,food=true,fruit="kelp_leaf"}}
crop_stage_names=split"small,medium,large"

catalog_names={}
catalog_ids={}
catalog_defs={}
_wall_map={}
_brk_map={[13]="stone"}
_catalog_ready=false

function crop_stage(t0,g)return end
function crop_state(t0,d)local s=min(1+flr((t-t0)/d.grow),3)return crop_stage_names[s],s>=3 end

function catalog_rebuild()
 catalog_names=split(catalog_names_raw)
 catalog_ids={}
 for i=1,#catalog_names do
  catalog_ids[catalog_names[i]]=i
 end
 catalog_defs=split2d(catalog_defs_raw)
 _wall_map={}
 for d in all(catalog_defs) do
  if d[3]=="C" and d[4]=="w" then
   _wall_map[tonum(d[2])]=d[1]
  end
 end
 _catalog_ready=true
end

function catalog_ensure()
 if not _catalog_ready then catalog_rebuild() end
end

function catalog_export()
 return {names_raw=catalog_names_raw,defs_raw=catalog_defs_raw}
end

function catalog_import(names_raw,defs_raw)
 if(names_raw)catalog_names_raw=names_raw
 if(defs_raw)catalog_defs_raw=defs_raw
 catalog_rebuild()
end
