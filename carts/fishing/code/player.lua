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
 pl.move_from_x,pl.move_from_y=gx,gy
 pl.move_to_x,pl.move_to_y=gx,gy
 pl.move_t,pl.move_dur,pl.moving=1,6,false
 pl.update=update_pl
 pl.regs={objs.to_update,objs.to_draw[2]}
 register_to_regs(pl)
 return pl
end

function update_pl(pl)
 pl.animt+=0.01
 pl.x,pl.y=pl_x,pl_y
 local dx,dy=dirx[butarr[1+(btn()&15)]],diry[butarr[1+(btn()&15)]]
 if game_state=="transition" or inv.open then return end
 if pl.moving then
  pl.move_t+=0.75
  local t=pl.move_t/pl.move_dur
  pl_x=pl.move_from_x+(pl.move_to_x-pl.move_from_x)*t
  pl_y=pl.move_from_y+(pl.move_to_y-pl.move_from_y)*t
  if t>=1 then
   pl.moving=false
   pl_x,pl_y=pl.move_to_x,pl.move_to_y
  end
 elseif dx!=0 or dy!=0 then
  pl.facedx,pl.facedy=dx,dy
  if(dx!=0)pl.faceleft=dx>0
  local tx,ty=pl_x+dx*8,pl_y+dy*8
  local ox,oy=pl.x,pl.y
  pl.x,pl.y=tx,ty
  local hit=cmap(pl)
  pl.x,pl.y=ox,oy
  if not hit then
   pl.move_from_x,pl.move_from_y=pl_x,pl_y
   pl.move_to_x,pl.move_to_y=tx,ty
   pl.move_t,pl.moving=0,true
  end
 end
 pl.state=pl.moving and "run" or "idle"
 local rx128,ry128=rx*128,ry*128
 local nx,ny=rx,ry
 if pl_x<rx128 then nx=rx-1 elseif pl_x>rx128+128 then nx=rx+1 end
 if pl_y<ry128 then ny=ry-1 elseif pl_y>ry128+128 then ny=ry+1 end
 pl_x=mid(4,pl_x,WORLD_CHUNKS_X*128-4)
 pl_y=mid(4,pl_y,WORLD_CHUNKS_Y*128-4)
 nx=mid(0,nx,WORLD_CHUNKS_X-1)
 ny=mid(0,ny,WORLD_CHUNKS_Y-1)
 if(nx!=rx or ny!=ry)start_transition(nx,ny)
 pl.x,pl.y=pl_x,pl_y
 if(rnd(1)<0.02)create_bubble(pl_x+rndrange(1),pl_y)
end