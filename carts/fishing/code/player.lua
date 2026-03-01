butarr=split"1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1"
dirx=split"0,-0.15,0.15,0,0,-0.0975,0.0975,0.0975,-0.0975"
diry=split"0,0,0,-0.15,0.15,-0.0975,-0.0975,0.0975,0.0975"
dirnx=split"0,-1,1,0,0,-0.707,0.707,0.707,-0.707"
dirny=split"0,0,0,-1,1,-0.707,-0.707,0.707,0.707"
lastdir=1

function create_pl(x,y)
 local p=create_obj(x,y)
 p.cm,p.ingr,p.ingr_nam,p.name=true,{},{},"pl"
 p.state,p.faceleft,p.facedx,p.facedy="idle",true,1,0
 p.update=update_pl
 p.regs={objs.to_update,objs.to_draw[2]}
 register_to_regs(p)
 return p
end

function update_pl(p)
 p.animt+=0.01
 if(game_state=="transition")return
 if(inv.open) return

 if inv.placing then
  -- grid-based movement while placing
  if not p.grid_snapped then
   p.x=flr(p.x/8)*8+4 p.y=flr(p.y/8)*8+4
   p.vx,p.vy=0,0
   p.grid_snapped=true
  end
  local gdx,gdy=0,0
  if(btnp'0')gdx=-1
  if(btnp'1')gdx=1
  if(btnp'2')gdy=-1
  if(btnp'3')gdy=1
  if gdx!=0 or gdy!=0 then
   p.facedx,p.facedy=gdx,gdy
   if(gdx!=0)p.faceleft=gdx>0
   local nx,ny=p.x+gdx*8,p.y+gdy*8
   local ox,oy=p.x,p.y
   p.x=nx if(cmap(p))p.x=ox
   p.y=ny if(cmap(p))p.y=oy
  end
  p.state="idle"
 else
  p.grid_snapped=false

  local dir=butarr[1+(btn()&0b1111)]
  if lastdir!=dir and dir>=5 then
   p.x=flr(p.x)+0.5 p.y=flr(p.y)+0.5
  end
  local dx,dy=dirx[dir],diry[dir]
  p.vx+=dx p.vy+=dy
  lastdir=dir

  if(dir!=1)p.facedx=dirnx[dir] p.facedy=dirny[dir]

  local ox=p.x p.x+=p.vx
  if cmap(p) then p.x=ox p.vx=0 end
  local oy=p.y p.y+=p.vy
  if cmap(p) then p.y=oy p.vy=0 end

  if(btnp(4) and not btn(5) and p.ingr[1])p.ingr[1]:drop()

  local ns=(abs(p.vx)>0.1 or abs(p.vy)>0.1) and "run" or "idle"
  if ns!=p.state then p.state=ns p.animt=0 end
  if(p.vx!=0)p.faceleft=p.vx>0
 end

 local rx128=rx*128
 local ry128=ry*128
 local nx,ny,wx,wy=rx,ry,0,0
 if p.x<rx128 then
  if rx==0 then nx,wx=WORLD_CHUNKS_X-1,-1 else nx=rx-1 end
 elseif p.x>rx128+128 then
  if rx==WORLD_CHUNKS_X-1 then nx,wx=0,1 else nx=rx+1 end
 end
 if p.y<ry128 then
  if ry==0 then ny,wy=WORLD_CHUNKS_Y-1,-1 else ny=ry-1 end
 elseif p.y>ry128+128 then
  if ry==WORLD_CHUNKS_Y-1 then ny,wy=0,1 else ny=ry+1 end
 end
 if(nx!=rx or ny!=ry)then start_transition(nx,ny,wx,wy) end
 if(t%15==0)create_bubble(p.x,p.y,3)
end