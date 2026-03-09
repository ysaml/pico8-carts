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
    
 inv={
  open=false,slots={},cur=1,
  placing=false,pslot=0,cd=0,swap_from=0,
  eq=1,eqn="net",
  last_inv=11,
  mobj=nil,mslots={},mrunning=false,mtimer=0,
  lobj=nil,lslots={},
  tab=1,tabs=split"farming,tools,machines",
  ticons=split"♥,★,◆",
  csel=1, -- craft list selection index
  ccd=0
 }
 inv_add"net" inv_add"kelp_seed" inv_add("stick",2)

 progress={
  quest=split2d"plant kelp seed,plant,kelp_seed|create scissors,craft,scissors",
  qidx=1,note=nil,nt=0,invmark=nil,nofish=false,nofishp=false
 }
 progress_note("quest: "..progress.quest[1][1],180)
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
 _ru3={objs.to_update,objs.to_draw[3]}
 for d in all(split2d"pl,idle,.05,32,32,33,33,32,32,33,33,32,32,33,32,33,34,35,36,37,38,39|pl,run,.05,48,49,50,51|kelp_seed,small,.065,104|kelp_seed,medium,.065,109,110,111|kelp_seed,large,.065,105,106,107,108")do
  if(not anim_info[d[1]])anim_info[d[1]]={dt=d[3]}
  anim_info[d[1]][d[2]]={}
  for i=4,#d do add(anim_info[d[1]][d[2]],d[i])end
  anim_info[d[1]].dt=d[3]
 end
 create_fish(64,12,"fish_1",1000)
 pl=create_pl(64,20)
 game_state="playing"
end

function _update60()
 for obj in all(objs.to_update)do obj:update()end
 if(inv)upd_inv()
 upd_progress()
 t+=1
 if t%500==0 and #objs.trsh<36 then
  local x,y=mid(12,rnd'128',116),mid(12,rnd'128',116)
  spawn_o(x,y,t<1500 and'can'or rnd(_spawn_pool))
 end
end

function _draw()
 cls(0)pal(15,0)
 map(0,0,0,0,16,16)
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
 draw_progress_ui()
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


function progress_note(msg,tm)
 if(not progress)return
 progress.note,progress.nt=msg,tm or 120
end

function inv_count(nm)
 if(not inv or not inv.slots)return 0
 local n=0
 for i=1,15 do
  local s=inv.slots[i]
  if(s and s.name==nm)n+=s.n
 end
 return n
end

function _progress_done(q)
 local p=progress
 if(not p)return
 sfx(3)
 p.qidx+=1
 p.invmark=nil
 progress_note(p.quest[p.qidx] and"quest: "..p.quest[p.qidx][1] or"all quests done",p.quest[p.qidx] and 180 or 180)
 progress_note("done: "..q[1],90)
end

function progress_try(act,nm)
 local p=progress
 if(not p or not p.quest)return false
 local q=p.quest[p.qidx]
 if(not q)return false
 if((q[2]or"craft")==act and(q[3]or q[2])==nm)then
  _progress_done(q)
  return true
 end
 return false
end

function upd_progress()
 local p=progress
 if(not p or not objs)return
 if(p.nt>0)p.nt-=1
 local q=p.quest[p.qidx]
 if q then
  local qa,qn=q[2]or"craft",q[3]or q[2]
  if qa=="plant" and qn then
   if(p.invmark==nil)p.invmark=inv_count(qn)
   local c=inv_count(qn)
   if(c<p.invmark)then _progress_done(q)
   else p.invmark=c end
  elseif(qa=="have" and qn)then
   if(inv_count(qn)>=max(1,tonum(q[4])or 1))_progress_done(q)
  else p.invmark=nil end
 end
 p.nofish=#objs.en<=0
 if(p.nofish and not p.nofishp)progress_note("no fishes left :(",180)
 p.nofishp=p.nofish
end

function draw_progress_ui()
 local p=progress
 if(not p)return
 local msg,col,bg
 if p.nofish then msg="no fishes left :("
 elseif p.quest[p.qidx] then msg="quest: "..p.quest[p.qidx][1]
 elseif p.nt>0 and p.note then msg=p.note end
 if(not msg)return
 po(msg,mid(1,62-#msg*2,127-#msg*4-6)+3,1)
end