function _init()
 poke(0x5f5f,0x10)
 memset(0x5f70,0xff,16)
 shake,t=0,0
 init_game()
 fade()
 menuitem(1,"exit to menu",menu)
end

function menu()
 fade(0,-100,30)
 tmr=30
 while tmr>0 do
  tmr-=1
  _update60()_draw()flip()
 end
 cls()load("menu.p8")
end

function init_game()
    music(0)
 inv={
  open=false,slots={},cur=1,
  placing=false,pslot=0,cd=0,swap_from=0,
  eq=1,eqn="net",
  last_inv=11,
  mobj=nil,mslots={},mrunning=false,mtimer=0,
  lobj=nil,lslots={},
  tab=1,tabs=split"tools,farming,machines,furniture",
  ticons=split"★,웃,◆,⌂",
  csel=1, -- craft list selection index
  ccd=0
 }
 inv_add"net" inv_add("kelp_seed",2) inv_add("stick",2) inv_add("stone",2) 
-- load map data into mget/mset cache
 reload(0x3200,0x3200,256,"mapdata.p8")
 for y=0,15 do
  for x=0,15 do
    mset(x,y,peek(0x3200+y*16+x))
  end
 end
 reload(0x3200,0x3200,0x1100)

 objs={to_update={},ingr={},en={},to_draw={},trsh={}}
 for i=0,4 do objs.to_draw[i],anim_info={},{} end
 _ru3,td,repro={objs.to_update,objs.to_draw[3]},0,0
 anim_info={
  pl={dt=.05,
    idle=split"32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39",
    run=split"48,49,50,51"},
  kelp_seed={dt=.065,
    small=split"104",
    medium=split"109,110,111",
    large=split"105,106,107,108"},
}
 create_fish(64,14,"fish_1")
 pl=create_pl(64,100)
end

function _update60()
 if not inv.open then 
  for obj in all(objs.to_update)do obj:update() end
    if td%400==0 and #objs.trsh<36 then
      local x,y=mid(12,rnd'128',116),mid(12,rnd'128',116)
      spawn_o(x,y,(td<1500 and'can') or rnd((rnd'1' < 0.2 )and _spawn_pool or split"can,stick,stick,stick,stone,plastic,paper"))
    end
  end
 if(inv and not tmr)upd_inv()
 t+=0.01
 td+=1
 repro=max(0,repro-.5)
end

function _draw()
 cls(0)pal(15,0)
 
 tx,ty=_faced_txty()
 map(0,0,0,0,16,16)
 if (t < 500) wobble_text"grow 8 fish"
 if #objs.en<1 and not tmr then
    wobble_text"press ❎+🅾️ to restart"
    if (btnp'4' and btnp'5') menu()
 elseif #objs.en>7 then 
    wobble_text"congrats, you win!"
 end
 for y=0,18,2 do
  for x=0,18,1.2 do
   local wx,wy=x*8,y*8
   local p=sin((time()-wx*.01-wy*.02)*.2)
   if(p<.8)fillp(ˇ)if(p>.5)rectfill(wx,wy,wx+15,wy+15,13)
  end
 end
 fillp()
 draw_objects()
 if(inv.placing)draw_place_cursor()else draw_held_tool()
 camera()
 local ht=inv_tool()
 if(inv.open)draw_inv_menu()
 if(ht and not inv.open)po(ht.name)
 if(inv.placing)po("❎:place 🅾️:cancel")
 pal()
 if _pf>0 then
  _pi=_pf==1 and _pe or _pi+(_pe-_pi)/_pf
  _pf-=1
 end
 local pix=6+flr(_pi/20+.5)
 if pix!=6 then
  for x=0,15 do pal(x,_shex[sub(_pl[x],pix,pix)],2)end
 else pal()end
end

_shex={}
for i=0,15 do _shex[sub("0123456789abcdef",i+1,i+1)]=i end
_pl=split"00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
for i=1,#_pl do _pl[i-1]=_pl[i]end _pl[16]=nil
_pi,_pe,_pf=0,0,0

function fade(from,to,f)
 _pi,_pe,_pf=from or-100,to or 0,f or 30
end

function wobble_text(s)
 local x=64-#s*3
 for i=1,#s do
  local p=t*2-(i-1)*.08
   po(sub(s,i,i),x+(i-1)*6+sin(p),3+sin(p)*1.2,7,"c")
 end
end