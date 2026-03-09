butarr=split"1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1"
dirx=split"0,-1,1,0,0,-1,1,1,-1"
diry=split"0,0,0,-1,1,-1,-1,1,1"
pl_x,pl_y=0,0

function create_pl(x,y)
 local pl=create_obj(x,y)
 local gx,gy=flr(x/8)*8+4,flr(y/8)*8+4
 pl.cm,pl.ingr,pl.name=true,{},"pl"
 pl.state,pl.faceleft,pl.facedx,pl.facedy="idle",true,1,0
 pl_x,pl_y,pl.x,pl.y=gx,gy,gx,gy
 pl.move_from_x,pl.move_from_y,pl.move_to_x,pl.move_to_y=gx,gy,gx,gy
 pl.move_t,pl.move_dur,pl.moving=1,6,false
 pl.update=update_pl
 pl.regs={objs.to_update,objs.to_draw[2]}
 register_to_regs(pl)
 return pl
end

function update_pl(pl)
 pl.animt+=0.01
 pl.x,pl.y=pl_x,pl_y
 local b=butarr[1+(btn()&15)]
 local dx,dy=dirx[b],diry[b]
 if(inv.open)return
 if pl.moving then
  pl.move_t+=0.75
  local mt=pl.move_t/pl.move_dur
  pl_x=pl.move_from_x+(pl.move_to_x-pl.move_from_x)*mt
  pl_y=pl.move_from_y+(pl.move_to_y-pl.move_from_y)*mt
  if(mt>=1)pl.moving,pl_x,pl_y=false,pl.move_to_x,pl.move_to_y
 elseif dx!=0 or dy!=0 then
  pl.facedx,pl.facedy=dx,dy
  if(dx!=0)pl.faceleft=dx>0
  local tx,ty=pl_x+dx*8,pl_y+dy*8
  local ox,oy=pl.x,pl.y
  pl.x,pl.y=tx,ty
  if(not cmap(pl))pl.move_from_x,pl.move_from_y,pl.move_to_x,pl.move_to_y,pl.move_t,pl.moving=pl_x,pl_y,tx,ty,0,true
  pl.x,pl.y=ox,oy
 end
 pl.state=pl.moving and"run"or"idle"
 pl_x,pl_y=mid(4,pl_x,124),mid(4,pl_y,124)
 pl.x,pl.y=pl_x,pl_y
 if(t%100==0)create_bubble(pl_x+rndrange(1),pl_y)
end