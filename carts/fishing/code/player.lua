butarr=split"1,2,3,1,4,6,7,4,5,9,8,5,1,2,3,1"
dirx=split"0,-0.15,0.15,0,0,-0.0975,0.0975,0.0975,-0.0975"
diry=split"0,0,0,-0.15,0.15,-0.0975,-0.0975,0.0975,0.0975"
dirnx=split"0,-1,1,0,0,-0.707,0.707,0.707,-0.707"
dirny=split"0,0,0,-1,1,-0.707,-0.707,0.707,0.707"
lastdir=1

function create_pl(x,y)
 local p=create_obj(x or 64,y or 64)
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

 local rx128=rx*128
 local nx=rx+(p.x<rx128 and rx>world_min_idx and -1 or p.x>rx128+128 and rx<world_max_idx and 1 or 0)
 local ry128=ry*128
 local ny=ry+(p.y<ry128 and ry>world_min_idx and -1 or p.y>ry128+128 and ry<world_max_idx and 1 or 0)
 if(nx!=rx or ny!=ry)start_transition(nx,ny)
 if(t%15==0)create_bubble(p.x,p.y,3)
end