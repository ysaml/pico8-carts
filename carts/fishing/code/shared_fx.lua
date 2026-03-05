function po(t,x,y,c,bg)
 ?"\#"..(c or 0)..(t),x or 2,y or 121,bg or 7
end

function _fade_init()
 if _shex then return end
 _shex={}
 for i=0,15 do
  _shex[sub("0123456789abcdef",i+1,i+1)]=i
 end
 _pl=split"00000015d67,0000015d677,00249a77777,0000249a777,0000249a777,000015d6777,0015d677777,015d6777777,000028ef777,000249a7777,00249a77777,00013b77777,00013c77777,00015d67777,00024ef7777,0024ef77777"
 for i=1,#_pl do
  _pl[i-1]=_pl[i]
 end
 _pl[16]=nil
 _pi,_pe,_pf=0,0,0
end

function fade(from,to,f)
 _fade_init()
 _pi,_pe,_pf=from or -100,to or 0,f or 30
end

function draw_fade()
 _fade_init()
 if _pf>0 then
  if _pf==1 then
   _pi=_pe
  else
   _pi+=(_pe-_pi)/_pf
  end
  _pf-=1
 end
 local pix=6+flr(_pi/20+.5)
 if pix!=6 then
  for x=0,15 do
   pal(x,_shex[sub(_pl[x],pix,pix)],2)
  end
 else
  pal()
 end
end
