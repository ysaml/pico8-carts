--terra - a terraria demake
--by cubee 🐱
cartdata"cubee_terra"
function _init()
for i=-32768,0x55ff do
poke(i)
end
_reload()tospr("eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeaeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee9eeeeee8aeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeaeeeeeeae9eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee88eae88eee9a8eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee88aa988a9a9a9aa9aeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8a9aaaaaaaaa9aaaaaaaeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee9a229aa929929929a98eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8aa233294444443339aaeeeeeeee89eeeeeeeeeeeae9eeeeeeeeeeeaaeeeeeeeea944343444433342aa988eeeeeeeaee9e9eeeeee9aeeeeeeeeeeee9e9eeeeee8a9333343333333339aaaeea8eeee9e8e9eeeeeee898ee8eeeeaeee8eaeeeeee8a233333343332232aaa889e8ee8a99a8a898e88a89aea988ee89e88899eeeeeea92929243329aa99aaaa9a9988ea9a9aaaa999a9a9aaaaa8e8eae89a9a9aeeee8aaa9a934439aaaaaaaaaaa9aa9a9aa999aaaaaaaaa999aaa9888a999aa88eeee9aaaa243639aaaa996119aaaaa92222439aaaa929226b9aaaa9a934229a9eeeeeaaaa23762aaaa91777b79aaa9343344432aa9343344771aaaa93444429a8eeee8aa9336139aa96b7617769aa93443233439a93443333679aaa23223432a9eeeeaaaa267139aa97769a9661aa23432992342a24332923161aa933aa9342a98eee8aa936732aa96b19aaa1329a93349aa9333993439aa93169aa22aaa243999eeee9aa371339aa1771111743aa93439aa9239a94339aa9239aaaaaaa9233998eee8a9a2673399ab16b671622aa93349aaaaaaa93439aaaaaaaa999992333998eeee9a936b32aa9776199a99aaaa2332aaaaaaa93332aaaaaaaa233334332a9eeeee8aa21732aa93449aaaaaaaa93432aaaaaaa933329aaaaaa93333333339a9eeee9a933139aaa93329a99329aa2339aaaaaaaa2339aaa9aa92339aa9332a98eeee892333329aaa2433223329a933329aa9aaa933329a9aaaa2333223333a9eeeee8a933339aaaa93333332aaa93339aaaaaaa93339aaa9aaa992233333399eeeee99233339a9a9a923232aaaa93229a9999a993229a9a99a99aaa922333999eeee8a29929a98889aa9a9aa99aa99a998e8e98a99aa9898998e989aa9992a98eeeee899aa998eeee99aaaa88e899899eeeeeee99898eeeeeeeeee889a9aaa98eeeeee8998eeeeeeeee8e8eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee899a98eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee",64,64,0)
t,mouse,mute,cam_x,cam_y,actx,acty,bosshp,
env,spawns,bgs,around,
stats,
palettes,
recipes,
toolstat,
drops=
0,dget(0)==1,dget(1)==1,0,0,0,0,0,
{__index=_ENV},{},split"0,0,16,16,16",split"-1,-1,0,-1,1,-1,-1,0,1,0,-1,1,0,1,1,1",
split[[gslime|10|14|6|0|59:1|slime|0.8|1|0|0|176|0|1|1
,bslime|13|25|8|2|59:2|slime|1|1|0|0|144|0|1|1|12:13:7|0|0.875
,rslime|1|42|15|4|59:2_20:1|slime|1|1|1|0|144|0|1|1|0:1:6|0|0.875
,yslime|4|42|16|7|59:3_21:1|slime|1|1|1|0|144|0|1|1|3:4:5
,jslime|10|50|18|6|59:4|slime|1|1|1|0|144|0|1|1|9:10:5
,jspike|10|40|20|8|60:1_59:-4|slime|1|1|1|0|195|0|1|1|9:10:5:2:3
,eye|15|55|18|2|54:1|eye|0.8|1|0|1| 1.5|10.5|1|1|13:2:0:15
,caye|15|60|18|4|54:1|eye|0.7|1|0|1|1.5|10.5|1|1|6:2:7:15
,grye|9|55|20|0|54:1|eye|0.8|1|0|1|1.5|10.5|1|1|13:8:0:9
,zombie|9|40|14|6|59:3|fighter|0.5|0.3|0|0|146|0|1|1|0:2:3:1:6
,twigie|9|40|16|4|59:3|fighter|0.55|0.3|0|0|146|0|1|1|0:2:3:1:2:9
,femaie|9|32|12|3|59:3|fighter|0.6|0.3|0|0|146|0|1|1|2:2:3:1:15:3
,baldie|9|36|15|5|59:3|fighter|0.5|0.3|0|0|146|0|1|1|2:2:3:1:6:15
,eater|8|38|24|8|61:1_____________________________________________________________________________________________99:1|flying|0.5|1|0|1|1.5|12.5|1|1|1|0|1.4
,bat|13|15|13|2|86:1|flying|0.8|1|0|0| 162|0|1|1|12:13:5
,jbat|2|30|20|4|89:1|flying|0.8|1|0|0| 162|0|1|1|1:2:4
,hornet|3|46|26|12|60:1|flying|0.5|1.5|1|0|166|0|1|1
,honeyt|4|42|28|12|60:1|flying|0.6|1.5|1|0|166|0|1|1|4:5:2:3:4
,leafyt|9|38|30|14|60:1|flying|0.6|1.5|1|0|166|0|1|1|3:4:8:9:10
,skeleton|7|40|20|8|52:3_52:5_56:1|fighter|0.6|0.4|0|0|182|0|1|1|1:2:3:12:1
,pantston|7|40|22|8|52:3_52:5_56:1|fighter|0.6|0.4|0|0|182|0|1|1|1:2:3:2:6
,headacon|7|44|20|12|52:3_52:5_56:1|fighter|0.6|0.4|0|0|182|0|1|1|8:3:4:9:1
,cohbeetle|15|40|20|10|93:-1|fighter|1|0.5|0|0|164|0|1|1|1:15:15:3:2
,lacbeetle|15|40|20|10|93:-1|fighter|1|0.5|0|0|164|0|1|1|2:15:3:1:0
,cyabeetle|13|40|20|10|93:-1_20:2|fighter|1|0.5|0|0|164|0|1|1|12:13:13:1:0
,eocservant|15|8|12|0|0:1|flying|1|0.6|0|1|1.5|14.5|1|1
,marcoservant|2|20|16|0|0:1|flying|1|0.9|0|1|1.5|16.5|1|1
,tentacle|10|200|22|10|0:1||0|1|0|1|1.5|22.5|1|1|8:9:3:4:5:9:10:8:9:10:11:12:13:14:10
,eoc|15|2400|14|12|23:-18|eoc|0|1|0|1|19.5|22.5|3|3|1|1200|1.1
,kingslime|13|1800|22|10|20:-7_21:-7_22:-7|slime|0|1|1|0|230|0|3|2
,marco|1|3700|28|13|98:-1_55:-6|eoc|0|1|0|1|36|23|4|4|1|2100|1.4
,plantera|10|4200|40|16|90:5||0|1|0|1|27.5|22.5|3|3
,seed|10|1|25|0||projectile|0|1|1|1|1.5|18.5|1|1
,marcolaser|10|1|16|0||projectile|0|1.8|1|1|1.5|20.5|1|1|12:13
,stinger|10|1|13|0||projectile|0|0.7|1|1|1.5|24.5|1|1|0:0:0:0:0:2:3
]],
split([[
130,132,4,
9,10,5,134,
131,3,139,7,
1,140,12,136,128;

128,130,132,
4,137,133,5,
1,131,3,6,
129,1,140,2,128;

0,128,130,
132,4,130,133,
129,1,131,13,
0,129,1,130,0;

0,0,128,
128,132,128,130,
0,129,1,5,
0,0,129,128,0;

0,0,0,
0,128,0,128,
0,0,129,130,
0,0,0,0,0;
]],";"),
split([[
17:3|5,59;
68:1|17:3,5:4;
14:2|5;
5|14:2;
78:1:15|5:6;
13:1:16|3:2;
64:1:16|19:2;
70:1:16|21,3;
75:1:15|5:5;

87:1:15|86:2,93;
87:2:4|9:3;
103:1:4|96:1,55:2,98;
96:1:18|89:10,55:2;

74:1:4|55:1,61:2,52:99;

107:100:4|52:100,98:1;
105:30:18|52:30,58:2;

80:15|17:1,52:15;
52:25:15|3:1,5:1;

73:1:4|55:1,61:2,51:99;

106:50:18|51:50,55:1;
106:50:18|81:50,55:1;

81:20:18|57:1;
51:25:18|56:1;

92:1:4|57:2,59:99;

15|5:10;
16:1:15|5:4,3:10,17:3;
18:1:15|56:5;
4:1:18|58:4,98:1;

91:1:4|53,90:4;
65:1:4|85,90:4;

104:1:4|58:3,89:3,98:1;

53:1:4|24,84,34;
8:1:4|72,55:2;
94:1:4|93:5,95;

102:1:4|60:10,89:8;

84:1:18|60:10,89:8;
85:1:18|50,55:2;
95:1:18|48,55:1;

101:1:18|55:4,61:6;

55:1:16|23:3;
24:1:18|55:3;
26:1:18|55:4;
72:1:15|17:4,5:6;

100:1:18|58:7;

58:1:16|22:4;
34:1:18|58:2;
28:1:18|58:3;
33:1:18|58:3,5:4;
35:1:18|58:2,5:3;
32:1:18|58:2,5:3;

57:1:16|21:4;
38:1:18|57:2;
29:1:18|57:3;
37:1:18|57:3,5:4;
39:1:18|57:2,5:3;
36:1:18|57:2,5:3;

56:1:16|20:3;
42:1:18|56:2;
30:1:18|56:3;
41:1:18|56:3,5:3;
43:1:18|56:2,5:3;
40:1:18|56:2,5:3;

46:1:15|5:2;
31:1:15|5:3;
45:1:15|5:3;
47:1:15|5:3;
44:1:15|5:3;

69:4:15|5;
66:4:15|2;
67:4:15|3;
71:4:15|7;
76:4:15|12;

5:1:15|69:4;
2:1:15|66:4;
3:1:15|67:4;
7:1:15|71:4;
12:1:15|76:4;

1:4|2:4,89;
6:4|7:4,89;
10:4|2:4,61;

62:1:15|54:6;
63:1:18|59:15;
25:1:18|61:6,55:1;
88:1:4|89:6;

108:1:75|90:6,9:1,56:2,58:1;

77:1:4|90,55,61:8;
48:1:4|90:2,28,61:2;
49:1:4|90:2,56:2,54:2;
50:1:4|90:2,56:3;
9:1:4|90,87;
87:1:4|90,9;
3:20:4|90,12:20;
12:20:4|90,3:20;
99:1:4|90:2,24
]],";"),
split[[
0:block,
0:block,
0:block,
0:block,
0:block,
0:block,
0:block,
12:ranged:12:gel:1:1.3,
20:hpup:1:1,
0:block,
0:block,
0:block,
0:block,
0:block,
0:block,

0:block,
0:block,
0:block,
0:block,
0:block,
0:block,
0:block,
0:block,
20:melee:20,
0:summon:16:marco-22,
9:pick:15:2.4:0:1.1,
0:block,
11:ranged:26:arrow,
9:ranged:27:arrow,
8:ranged:28:arrow,
4:ranged:30:arrow,

9:hammer:28:5:0:1.1,
6:pick:17:1.8:0:1.1,
13:melee:20:1.1:0:1.1,
7:axe:26:1.8:0:1.1,
9:hammer:29:4,
6:pick:19:1.3,
11:melee:21,
6:axe:26:1.3,
7:hammer:30:4,
5:pick:20:1.1,
10:melee:21,
5:axe:27:1.1,
2:hammer:37:3,
4:pick:23,
7:melee:25,
3:axe:30,

8:ranged:20:arrow:0:1.1,
0:mirror,
24:ranged:48:bullet:0:1.2,
7:bullet:8:220,
4:arrow:3.5:52,
42:melee:21:1.15:1:1.2,
0,0,0,0,0,
0:gel:3:123:0:2,
0,0,
0:summon:16:eoc-53,
0:summon:16:kingslime-0,

0:block,
22:ranged:10:bullet:1,
0:block,
0:block,
0:block,
0:block,
0:block,
0:block,
6:ranged:26:gel,
8:bullet:8:220,
6:arrow:3.5:52,
0:block,
0:block,
0,
0:block,
100:pick:8:100,

7:arrow:4:80,
9:bullet:9:220,
0,0,
28:melee:30:1.3:0:1.3,
5:ranged:10:bullet:1:1.1,
15:hpup:60,
50:hpup:140,
0:summon:16:plantera-31,
0,0,
60:melee:18:1.2:1:1.4,
0:gel:4.5:123:0:3,
0,
22:ranged:18:arrow:1:1.1,
14:ranged:25:arrow:1,
0:boot:16:1.3,
0,
0,
22:melee:23:1.1:0:1.2,
5:armour,
8:armour,
13:armour,
0:boot:16:1.5:0:1.2,
13:melee:12:2:1:1.2,
18:arrow:3.2:105,
8:bullet:11:220:0:2,
14:arrow:4.5:107:0:2,
0:saturn,
]],
split[[
2,
2,
3,
4,
5,
7,
7,
8,
9,
2,
2
]]
pjump,pair,pdigt,pfall,pdiet,pswing,pangle,
mobs,lights,projectiles,craftable,items,parts,
invsel,invside,craftsel,
mode,nextmusic,currentmusic,worldmusic,
swingitem,drops[79],drops[82],drops[83],tilenames
=
true,true,0,0,0,0,0,
{},{},{},{},{},{},
1,1,1,
1,0,-1,0,
{id=0,usetime=10},78,5,5,
split([[forest grass
dirt
stone
cursed forge
wood
jungle grass
mud
flamethrower
life crystal
corrupt grass

ebonstone
grey brick
wooden platform
workbench
furnace
torch
anvil
clay
iron ore
silver ore
gold ore
demonite ore
light's bane
sigil of blight
nightmare pickaxe
sapling
gold bow
silver bow
iron bow
wood bow
gold hammer
gold pickaxe
gold broadsword
gold axe
silver hammer
silver pickaxe
silver broadsword
silver axe
iron hammer
iron pickaxe
iron broadsword
iron axe
wooden hammer
wooden pickaxe
wooden broadsword
wooden axe
shade bow
magic mirror
musket
musket ball
wood arrow
night's edge
lens
demonite bar
iron bar
silver bar
gold bar
gel
stinger
rotten chunk
suspicious-looking eye
slime crown
red brick
cubee's dogblaster
dirt wall
stone wall
campfire
wood wall
polished silver brick
jungle wall
wand of sparking
endless musket pouch
endless quiver
table
ebonstone wall
shadow orb
wooden door
the landshearer
flaming arrow
silver bullet


blade of grass
minishark
mushroom
healing potion
suspicious bulb
leafy seed
shimmering seed
terra blade
endless gel booster
beetle husk
beetle bow
demonite repeater
hermes boots

soul of blight
tentacle spike
gold armour
shadow armour
jungle armour
wasteland treads
goldery blattery
golden arrow
demonite bullet
blighted arrow
leinfors' hair protector
]],"\n")
generate()
loadplayer"100,100|46:1,45:1,47:1"
spawnplayer()
for k,i in next,recipes do
 local r=split(i,"|")
 recipes[k]={split(r[1],":"),split(r[2])}
 for j,o in next,recipes[k][2] do
  recipes[k][2][j]=split(o,":")
 end
end

if stat(6)~="" then
loadplayer(stat(6))
mode=2
end

music"0"
poke(0x5f36,16)
poke(0x5f5a,255)
end

function _update60()
menuitem(5,mute and "music: off" or "music: on",function()mute=not mute dset(1,mute and 1 or 0) end)

poke(0x5f5c,invopen and 0 or -1)
poke(0x5f2d,mode<3 and 1 or 0x3)
msx,msy,jb,ab,rbp,pgfx,invkey,pinvkey,pdef,jk,saturn=stat(32),stat(33),mouse and invopen and 5 or 4,mouse and invopen and 4 or 5,btnp(1),pgfx or "",btnp(6) or stat(28,8),invkey,0,btn(jb)or stat(28,44)

while stat(30) do
if(stat(31)=="コ")p=stat(4)
end

smolmap()

if mode<3 then

if stat(120) or p then
 if mode==2 then
  for i=0,p and 32767 or serial(0x800,0x8000,32767) do
   poke(0x8000+i,(p and ord(p[i+1]) or @(0x8000+i))-32)
  end
  spawnplayer(php)

 else
  if not p then
   p=""
   serial(0x800,0x4300,4864)
   for i=0,4864 do
    p..=chr(@(0x4300+i))
   end
  end
  loadplayer(p)
 end
 loadedfile=true
end

if(btnp(5))load"#terra_char_edit"

if btnp(4) or loadedfile then
 mode+=1
 loadedfile,p=ssfx"7,0"
end

if mode>2 then
 _reload()
end

else
menuitem(4,mouse and "mouse: on" or "mouse: off",function()mouse=not mouse dset(0,mouse and 1 or 0) end)

lights,mx,jpow={},1,1

menuitem(1,"save",function()
sp,sw=php..","..php_max..","..phurt..","..orbsmash..","..worldtime.."|",""

genprint"processing player..."
for k,i in next,inventory do
sp..=i.id..":"..i.amount..(k<#inventory and "," or "|")
end

genprint"processing world..."
for i=0,32767 do
sw..=chr(@(i+0x8000)+32)
end

function a(s,s2)
printh(s,"@clip")
repeat
poke(0x5f30,1)
genprint(s2,"press pause to continue")
until btn(6)
end

a(sp..pgfx.."|","player copied to clipboard")
a(sw,"world copied to clipboard")

end)

bigmap()

-- inventory
for i in all(inventory) do
local _ENV,g=i,_ENV

local stats=
split(toolstat[id],":")
 or split"0,item"

type=stats[2] or "item"

tool=type=="pick" or type=="axe" or type=="hammer"

damage,var,usetime,
amount,autoswing,
scale,melee=
stats[1],stats[4],stats[3] or 16,
amount or 1,stats[5]==1 or tool or type=="block",
stats[6]or 1,type=="melee" or tool

if(type=="boot")g.mx,g.jpow=max(mx,var),max(jpow,scale)
if(type=="armour")g.pdef=max(pdef,damage)
if(type=="saturn")g.saturn=true
knockback=type=="melee" and var or 1

del(inventory,amount<=0 and _ENV)
end

if invside==1 then
invsel=loop(invsel-stat(36),inventory)
else
craftsel=loop(craftsel-stat(36),craftable)
end
if invopen then
if(mouse)invside=msx\64

if invside>0 then
 if(btnp(0) and #craftable>0)invside=0
 if(btnp(2))invsel-=1
 if(btnp(3))invsel+=1
 invsel=loop(invsel,inventory)

 -- trash
 if btnp(ab) then
  if hoveritem then
   trashslot,hoveritem=hoveritem
  else
   hoveritem,trashslot=trashslot
  end
  updaterecipes()

 -- hover
 elseif btnp(jb) or invkey and not pinvkey and hoveritem then
  if hoveritem then
   hoveritem=add_inventory(hoveritem,max(invsel,1))
  else
   hoveritem=deli(inventory,invsel)
  end

  updaterecipes()
 end

 invsel=min(invsel,#inventory)

-- craft
else
 if(rbp)invside=1
 if(btnp(2))craftsel-=1
 if(btnp(3))craftsel+=1
 craftsel=loop(craftsel,craftable)

 local recipe=craftable[craftsel]
 if recipe then
     local out,ing=unpack(recipe)
  if btnp(jb) then

      for i in all(ing) do
       local missing=true
       for _ENV in all(inventory) do
        if(id==i[1] and amount>=(i[2] or 1))missing=false

       end
       if(missing and avail)avail=ssfx"9,0"
      end

      if avail then

       for i in all(ing) do
        for _ENV in all(inventory) do
         if id==i[1] then
          amount-=i[2] or 1
         end
        end
       end
   
       -- find out
       local slot,ininv=1
       for a in all(inventory) do
        if a.id==out[1] then
         ininv=true
        end
        if(not ininv)slot+=1
       end
       if ininv then
        inventory[slot].amount+=out[2] or 1
       else
        add_inventory{id=out[1],amount=out[2] or 1}
       end
       ssfx"8,2"


   end
     end
  if(pbtn4 and not btn(jb))updaterecipes()
  pbtn4=btn(jb)
 else
  invside=1
 end
end

pjump=true
else

tx,ty,invside,craftsel,frc,bossmusic
=rnd"320",rnd"47",1,1,pair and 0.03 or 0.08
if(mget(tx,ty)==27)tree(tx,ty+1)

worldtime+=0.4
worldtime%=24000

if pdead then
 pdiet-=1

 if pdiet<=0 and jk then
  spawnplayer(max(php_max/2,100))
 end

else

 php+=t%100\99

 local bl,br=btn(0) or stat(28,4),btn(1) or stat(28,7)

 if bl then

  if(pxv>-mx)pxv-=pxv>0 and 0.15 or 0.08
  if(canturn)pflip=true

 elseif br then

  if(pxv<mx)pxv+=pxv<0 and 0.15 or 0.08
  if(canturn)pflip=false

 else

  pxv-=sgn(pxv)*frc
  if abs(pxv)<=frc then
   pxv=0
  end
 end

 pyv+=0.08

 -- right
 local d=0
 repeat
  local bx,by=(px+3+d)/8,py/8+0.375
  local b,t=mget(bx,by),fmget(bx,py/8-0.375,0)

  if fget(b,5) then
   door(bx,by,b,1)

  elseif pxv>0 and (t or fget(b,0)) then
   pxv=0
   px+=d
   if(br and not t)pyv,jk=min(pyv,-1),true
   break
  end
  d+=1
 until d>pxv or e

 -- left
 d=0
 repeat
  local bx,by=(px-4+d)/8,py/8+0.375
  local b,t=mget(bx,by),fmget(bx,py/8-0.375,0)

  if fget(b,5) then
   door(bx,by,b,-1)

  elseif pxv<0 and (t or fget(b,0)) then
   pxv=0
   px+=d
   if(bl and not t)pyv,jk=min(pyv,-1),true
  
   break
  end
  d-=1
 until d<pxv

 px+=pxv

 -- down
 d,pair=0,true
 repeat
  local y=(py+4+d)/8
  local l,r=mget(px/8-0.375,y),mget(px/8+0.25,y)
  if pyv>0 and (fget(l,0) or fget(r,0) or (l==14 or r==14) and not (btn(3) or stat(28,22))) then
   if(not jk)pjump=false
   pyv,pair=0
   py+=d

   pfall=max(pfall/8-13)
   if pfall>0 then
    php-=pfall*10\1
    piframes,pfall=30,0
    sfx(0,-1,phurt,12)
   end
         if jk and not pjump then
          pjump,pyv=true,-2.2*jpow
         end

   break
  end
  d+=1
 until d>pyv

 -- up
 d=0
 repeat
  local y=(py-5+d)/8
  local l,r=fmget(px/8-0.375,y,0),fmget(px/8+0.25,y,0)
  if pyv<0 and (l or r) then
   if l and r then
    pyv=0
    py+=d
   end
   if(not r)px+=1
   if(not l)px-=1
   break
  end
  d-=1
 until d<pyv

 if pjump and not jk then
  pyv=max(pyv,-0.2)
 end

 py+=pyv
 pfall+=pyv

 digx,digy=pflip and -7 or 7,(btn(3) and 7) or (btn(2) and -7) or 0
 if (btn(3) or btn(2)) and not (btn(0) or btn(1)) then
  digx=0
 end
 actx,acty,helditem
 =(mouse and cam_x+msx or px+digx)/8,(mouse and cam_y+msy or py+digy)/8,inventory[invsel] or {id=0,usetime=10}
 tile,canturn,a8x,a8y,hitype,hiuse,hid,hivar,hiscale,digging
 =mget(actx,acty),true,actx*8,acty*8,helditem.type,helditem.usetime,helditem.id,helditem.var,helditem.scale
 local svar=split(hivar,"-")

 if btn(ab) and (not helditem.tool or not mouse or dist(actx*8-px,acty*8-py)<32) then
 if lastitem==helditem then

  if not fget(hid,7) and pswing==0 and (btnp(ab) or helditem.autoswing) then
   pswing,swingitem=hiuse,helditem
  end

  if hid==91 then
   if(pdigt<=0)pdigt=hiuse*2sfx"3"add_projectile(px,py,pangle,2.5,35,97)

   pdigt-=1

  elseif helditem.tool then

   if hitype=="axe" and tile==83 or hitype=="pick" and fget(tile,1) and mget(actx,acty-1)~=83 or hitype=="hammer" and fget(tile,2)then
    digging=true
    pdigt+=hivar or 1
          if(pdigt%hiuse==1)sfx"4"

          if pdigt>=hiuse*3 then
           pdigt=0
           break_tile(actx,acty,tile)
          end

   end

  elseif hitype=="block" and pdigt%7==0 then

   if not mouse and hid==14 and pxv~=0 then
    acty+=1
   end

   local lt,tile,canplace=mget(actx,acty+1),mget(actx,acty)

   local function c(i)
    return fget(i,0) or fget(i,2) or i==14
   end
   for i=-1,1 do
    if tile==0 and (c(mget(actx+i,acty)) or c(mget(actx,acty+i))) then
     canplace=true
    end
   end

   if(hid<82 and fget(hid,4))canplace=fget(lt,0) or lt==14

   if canplace and hid~=tile and not fget(tile,0) and tile<83 then
    if(tile>0)break_tile(actx,acty,tile)

       sfx"4"
       mset(actx,acty,hid)
       helditem.amount-=1
         end

     elseif hitype=="ranged" and pswing==hiuse then

   ammosprite,ammodamage=-1

   for a in all(inventory) do
    if a.type==hivar then
     ammodamage=a.damage
     if(not fget(a.id,1))a.amount-=1

     add_projectile(px,py,pangle,a.usetime/2,helditem.damage+ammodamage,a.var,a.scale)
     ssfx(hivar=="gel" and "9,1" or "7,3")

     break
    end
   end

   if not ammodamage then
    pswing=0
    ssfx"9,0"
   end

  elseif hitype=="hpup" and btnp(ab) and pswing==hiuse then
   if php<php_max and not hivar or hivar and php_max<400 then
    if(hivar)php_max+=helditem.damage
    php+=helditem.damage
    helditem.amount-=1
    sfx"5"
   end

     elseif hitype=="summon" and (svar[1]~="marco" or timelight>1) and btnp(ab) and currentmusic==svar[2] then
   sfx"10"
   addmob(svar[1],px+80*sgn(rnd"-1"),py-40,true)
   helditem.amount-=1

   _reload()
   if(svar[1]=="plantera")tospr("eeee92f212ffff212f29eeeeeaae8222122ff2212228eaae54991221222222221221994544e812212222222212218e44eef811212222222212118feeee1f1111122222211111f1eeeee2f12f11222211f21f2eeeeee11a81f111111f18911eeeeee9aa9a1211112199aaaeeeeeaa98aa99a99aa9aa89aaeeeee98aa99a9cc9a89aa89eeeeeee999889e8ce9ce9aaeeeeeeeee898ceec8ec8e98eeeeeeeeeeeee88e8eee8ceeeeeeeeeeeeee8cee8ceeceeeeeeeeeeeeeeee8eee8eeeeeeeeeee",24,72,112)

  elseif hitype=="mirror" and btnp(ab) then
   spawnplayer(php)
   sfx"11"
  end

 end
 elseif pswing==0 then
  pdigt,lastitem=0,helditem
 end
 pswing,canturn=max(pswing-1),not (pswing>1 and (helditem.type=="melee" or helditem.type=="ranged"))

 -- music
 local floortile=mget(px/8,py/8+1)
 if floortile>=1 and floortile<=3 then
  worldmusic=py/8>47 and 12 or (worldtime<17500 and worldtime>4300 and 0 or 53)
 else
  worldmusic=tonum(split",,,,,31,31,,,22,22,22"[floortile]) or worldmusic
 end

 local a,d=(lastitem.usetime-pswing)/(lastitem.usetime*2)+0.1,4+4*hiscale
 wxo,wyo=
 cos(a)*(pflip and d or -d),
 sin(a)*d

end

for _ENV in all(parts) do
 yv=min(yv+0.07,3)
 xv*=0.98

 x+=xv
 y+=yv
 
 li-=1
 
 if(li<0)del(parts,_ENV)

end

for i in all(items) do
 local _ENV,g=i,_ENV

 yv,timer=min(yv+0.04,1.2),max(timer-1)
 xv*=0.95

 if not pdead and timer<=0 and abs(px-x)<24 and abs(py-y)<24 then
  xv+=(px-x)/50
  yv+=(py-y)/50
  if abs(px-x)<4 and abs(py-y)<4 then

   if id==0 then
    g.php+=20

   else
       local slot,ininv=1
       for a in all(inventory) do
        if a.id==id then
         ininv=true
        end
        if(not ininv)slot+=1
       end
       if ininv then
        g.inventory[slot].amount+=amount
       else
        add_inventory{id=id,amount=amount}
   
       end
       ssfx"7,2"

   end

   del(items,_ENV)
  end

 -- fall
 else

  local u,v=x/8,y/8
  local gnd=mget(u,v+0.25)
  if fget(gnd,0) or gnd==14 then
   yv=min(yv)
  end
  if fmget(u,v-0.25,0) then
   yv=max(yv)
  end
  if fmget(u,v,0) then
   xv=0
  end
 end

 x+=xv
 y+=yv

 del(items,#items>40 and i)

end

for _ENV in all(projectiles) do
 if fget(bulletsprite,0) then
  yv+=0.01
 end
 x+=xv
 y+=yv

 del(projectiles,(fmget(x/8,y/8,0) or pierce<=0) and _ENV)

end

-- spawning
if t%(6+#mobs)==1 and not pdead then
 local p,ata,adi=py\8,rnd(),80+rnd"24"
 local atx,aty,sp=(px+cos(ata)*adi)\8,p+sin(ata)*adi\8,true

 for ix=-8,8 do
  for iy=-7,7 do
   if mget(atx+ix,aty+iy)==68 then
    sp=false
   end
  end
 end

 if sp and not fmget(atx,aty,0) then
  local sptile,forest=mget(atx,aty+1),(worldtime<4300 or worldtime>17500) and
  "zombie,zombie,twigie,twigie,baldie,baldie,femaie,femaie,eye,eye,caye,grye" or
  "gslime,gslime,gslime,bslime"

  setspawns("10,11,12","eater")
  setspawns("6,7","jslime,jspike,jspike,jbat,jbat,jbat,jbat,hornet,hornet,honeyt,honeyt,leafyt,leafyt,lacbeetle")

  if p>76 then
   setspawns("1,2,3,5","bat,bat,bat,bat,bat,bat,skeleton,skeleton,pantston,headacon,rslime,rslime,rslime,cohbeetle")
   setspawns("19,20,21,22","bat,bat,skeleton,pantston,headacon,rslime,rslime,rslime,cyabeetle")

  elseif p>47 then
   setspawns("1,2","bslime,bslime,yslime,yslime,rslime")
   setspawns("3,5,19,20,21,22","bat,bslime,bslime,yslime,yslime,rslime")

  else
   setspawns("1,2,3,5",forest)
   setspawns("6,7","jslime,jbat,jbat")
   setspawns("19,20,21,22",nil)

  end

  if spawns[sptile] then
   addmob(rnd(split(spawns[sptile])),atx*8+4,aty*8+4)
  end
 end
end

-- mobs
distance,pangle,bosshp=120,pflip and 0.5 or 0,0
local cansting=split"hornet,honeyt,leafyt,jspike"
for i in all(mobs) do

 local hbscale,playerang,id,ai,collide,stoponwalls,friction,boss,bouncy,grav
 =1,0.25-atan2(px-i.x,py-i.y)%1,i.id,i.ai,true,true,true
 i.ispr=i.sprx

 if ai=="flying" then
  if i.rspr then
   i.sprx=1.5+t%20\10*2
  end
  i.iflip=i.xv<0
 end

do local _ENV=i

 if id=="eocservant" then
  collide,friction=false

 elseif id=="eoc" then
  spry,bossmus=22.5+t%20\10*4,41

 elseif id=="kingslime" then

  scale,vmod,bossmus,boss=
  0.6+hp/2000,1.5-hp/2500,41,true

  if hp~=php then
   addmob("bslime",x,y)
  end

  php=hp

 elseif id=="marco" then
  spry,bossmus,hbscale=23+t%20\10*5,41,0.65

 elseif id=="plantera" then
  spry,bossmus,ang,boss,collide,friction=
  22.5+t%20\10*4,41,playerang,true

  if t%(secondphase and 120 or 70)==0 then
   addmob("seed",x,y,true)
  end

  if hp<2200 then

   if not secondphase then
       for a=0,5 do
        addmob("tentacle",x,y,true,i)
       end
    secondphase,palette=true,"8:9:3:4:5:9:10:8:9:10:11:12:13:14:10"
   end

   s,sprx=0.022+sin(t/70)/50,31.5

  else

   s=0.004+sin(t/100)/100
  end

  xv+=s*sgn(px-x)
  yv+=s*sgn(py-y)
  xv,yv=mid(-0.5,xv,0.5),mid(-0.5,yv,0.5)

 elseif id=="tentacle" then
  angv,tang,collide,friction=
  angv or 0,host.ang+sin(t/100+irnd)*irnd

  sprx=1.5+(t+irnd*20)%20\10*2

  if ang>tang then
   angv-=0.0007
   if(ang>0.75 and tang<0.25)angv+=0.0005
  else
   angv+=0.0007
   if(tang>0.75 and ang<0.25)angv-=0.0005
  end
  angv,d=mid(-0.006,angv,0.006),
  30+sin(t/60+irnd)*14

  ang+=angv

  x,y=host.x+cos(ang-0.25)*d,host.y-sin(ang-0.25)*d

  if host.hp<=0 then
   hp=0
  end

 end

 ang%=1

 if ai=="fighter" then
  xv+=sgn(px-x)*(air and 0.005 or 0.03)*vmod
  grav,xv,friction=true,mid(-vmod,xv,vmod)
  iflip=xv<0
  ispr+=x/8%2

 elseif ai=="slime" then
  grav,jumpt,d,v,stoponwalls
  =true,jumpt or 60,d or sgn(rnd"-1"),angry and sgn(px-x) or d

  jumpt-=0.5*vmod

  if jumpt<=0 and not air then
   jumpt,yv,xv=
   80+rnd"40",-1.2-rnd(),v*vmod
  end

  ispr+=(jumpt<30 and t%20\10 or t%40\20)*w

 elseif ai=="flying" then
  bouncy,v,ang=
  true,0.02,playerang

  ispr+=t%20\10

  xv,yv=mid(-vmod,xv+cos(0.25-playerang)*0.01*vmod,vmod),mid(-0.5*vmod,yv+sin(0.25-playerang)*0.01*vmod,0.5*vmod)

 elseif ai=="eye" then
  bouncy,xv,yv=
  true,mid(-0.8,xv+sgn(px-x)*0.01,0.8),mid(-0.5,yv+sgn(py-y)*0.01,0.5)

  ispr+=t%20\10
  ang=atan2(yv,xv)%1+0.5

 elseif ai=="projectile" then
  ang,collide,friction=atan2(yv,xv)%1+0.5

  if angry then
   xv,yv,angry=cos(0.25-playerang)*vmod,sin(0.25-playerang)*vmod
  end

  if id=="stinger" and fmget(x/8,y/8,0) then
   x=-32000
  end

  x+=xv
  y+=yv

 elseif ai=="eoc" then
  ang,boss,collide,friction=playerang,true

  if hp<phaseswitch then
   damage,defence=23,0
   if(not secondphase)dashstate,secondphase=1,true
  end

  -- leave
  if timelight<=1 then
   yv-=0.02

  -- spin
  elseif dashstate==1 then
   angv,ang2=angv or -0.08,ang2 or ang
   angv+=0.002
   ang2+=max(angv)

   ang=ang2

   if(angv>0.2) dashstate=sfx"10" sprx=id=="marco" and 41 or 23.5

   xv*=0.97
   yv*=0.97

  -- dash
  elseif dashstate then

   if t%120==10 then
    va,v=0.25-playerang,(secondphase and 2.4 or 1.6)*vmod
    if(secondphase)sfx"10"
   end
   xv,yv=cos(va)*v,sin(va)*v
   v*=0.98

  -- above
  else

   if t%120==1 and (id=="marco" or not secondphase) then
    addmob(id.."servant",x,y,#mobs<12)
   end

   if t%30==0 and id=="marco" and secondphase then
    addmob("marcolaser",x,y,true)
    sfx"3"
   end

   xv,yv=mid(-vmod,xv+(x<px and (xv<0 and 0.1 or 0.05) or xv>0 and -0.1 or -0.05)*vmod,vmod),mid(-vmod,yv+(y<py-40 and (yv<0 and 0.1 or 0.05) or yv>0 and -0.1 or -0.05)*vmod,vmod)

  end

  if t%360==1 and dashstate~=1 then
   dashstate=not dashstate
  end

 end

 if grav then
  yv+=0.08
 elseif id=="marcoservant" then
  ang,collide,friction=t/60
 end

 pxw,pxh=w*4*scale*hbscale,h*4*scale*hbscale

 if collide then

     -- down
     d,air,left,right,down=0,true
     repeat
      local v=(y+pxh+d)/8
      local l,r=mget((x-pxw+1)/8,v),mget((x+pxw-2)/8,v)
      if yv>0 and (fget(l,0) or fget(r,0) or (l==14 or r==14) and y>=py-8) then
       y+=d
       yv,down,air=bouncy and min(-yv,-.5) or 0,true
       break
      end
      d+=1
     until d>yv

     -- up
     d=0
     repeat
      local v=(y-pxh-1+d)/8
      if yv<0 and (fmget((x-pxw+1)/8,v,0) or fmget((x+pxw-2)/8,v,0)) then
    yv=bouncy and max(-yv,.5) or 0
    y+=d
    break
      end
      d-=1
     until d<yv

     -- right
     d=0
     repeat
      local h=(x+pxw-1+d)/8
      if xv>0 and (fmget(h,(y-pxh)/8,0) or fmget(h,(y+pxh-1)/8,0)) then
       xv,right=bouncy and min(-xv,-.5) or 0,true
       x+=d
       break
      end
      d+=1
     until d>xv

     -- left
     d=0
     repeat
      local h=(x-pxw+d)/8
      if xv<0 and (fmget(h,(y-pxh)/8,0) or fmget(h,(y+pxh-1)/8,0)) then
       xv,left=bouncy and max(-xv,.5) or 0,true
       x+=d
       break
      end
      d-=1
     until d<xv

 end

 if(friction)xv*=down and 0.8 or 0.99

 x+=xv
 y+=yv

 -- fighter jump
 if ai=="fighter" and down and (left or right or y>py+2 and abs(px-x)<16) then
  yv=-2.2

 -- slime over tiles
 elseif ai=="slime" and v and xv==0 and not down then
  xv=v/10

 end

end

 if not pdead and piframes<=0 and abs(px-i.x)<i.pxw and abs(py-i.y)<i.pxh then
  php-=max(i.damage-pdef,1)
  piframes,pxv,pyv=30,sgn(px-i.x)*1.2,-1.2
  sfx(0,-1,phurt,12)
 end

    i.iframes,hit=max(i.iframes-1)
 if ai~="projectile" then

     -- p projectiles
     for a in all(projectiles) do
      if i.iframes==0 and abs(a.x-i.x)<i.pxw and abs(a.y-i.y)<i.pxh then
       i.hp-=max(a.damage-i.defence/2,1)
       kd,hit=sgn(a.xv),true
       a.pierce-=1
      end
     end

     -- hit enemies
     local r=4*helditem.scale-1
     if pswing>0 and helditem.melee and i.iframes==0 and abs(px+wxo-i.x)<i.pxw+r and abs(py+wyo-i.y)<i.pxh+r then
   i.hp-=max(helditem.damage-i.defence/2,1)
   kd,hit=pflip and -helditem.knockback or helditem.knockback,true
     end

 end

do local _ENV,g=i,_ENV

 if hit then
  iframes,angry=pswing,true
  if(knockback>0)xv,yv=kd*knockback,-knockback
  ssfx"6,0"
  splat(x,y,colour,1)
 end

 local cansee,sight,d=true,1,dist(px-x,py-y)

 if ai~="projectile" and (d<distance or boss) then

  local ba=0.25-atan2(py-y,px-x)
  repeat
   if(fmget((x-cos(ba)*sight)/8,(y-sin(ba)*sight)/8,0))cansee=false
   sight+=2
  until sight>d or not cansee

  if cansee then
   g.distance,g.pangle=boss and 0 or d,ba
  end
 end

 if cansee and t%140==0 and count(cansting,id)>0 then
  addmob("stinger",x,y,true)
  ssfx"8,0"
 end
 
 t=max(t+1)

 if(boss)g.bosshp,g.bossmax,g.bossmusic=hp,hpmax,bossmus

 -- die
 if hp<=0 then
  for k,itm in next,split(drop,"_") do
   if itm~="" then
    local it,am=unpack(split(itm,":"))
       for a=1,am<0 and abs(am) or am-rnd(k+1)\1 do
        additem(it,x,y)
       end
   end
  end
  splat(x,y,colour)
  ssfx"6,1"

  if(rnd"12"<1)additem(0,x,y)
  del(mobs,_ENV)

 -- despawn
 elseif d>360 or pdead then
  del(mobs,_ENV)
 end

end

end

piframes=max(piframes-1)

-- die
if php<=0 and not pdead then
php,pdiet,pdead,pswing=0,60,true,0
sfx"27"
end

cam_x,cam_y=mid(0,px-64,1920),mid(0,py-64,896)

if(mouse)pangle=0.25-atan2(py-cam_y-msy,px-cam_x-msx)

end

if helditem.id==17 then
add(lights,{px,py})
end

if invkey and not pinvkey and not pdead then
poke(0x5f30,1)
invopen=not invopen
ssfx(invopen and "7,0" or "7,1")
updaterecipes()
end

timelight,php=split"5,5,4,3,2,1,1,1,1,1,1,1,1,1,2,3,4,5,5,5,5,5,5,5,5"[worldtime\1000+1],min(php,php_max)

local nextmusic=bossmusic or worldmusic
if nextmusic~=currentmusic or stat(24)==-1 then
music(-1,1000)
currentmusic=nextmusic
end
if stat(24)==-1 then
music(nextmusic,1000,3)
end

end

t=max(t+1)

if(mute)music"-1"

end

function _draw()
smolmap()

respal()

cls"14"

if mode<3 then

 pal(split"130,132,4,9,10,5,134,131,3,139,7,1,140,12,136,128",1)

 bg(t/10)
 rotspr(64,20,sin(t/700)/40,11,26,8)
 cprint("a terraria demake",40)
 cprint(split"drop a player file here,drop a world file here"[mode],76)
 cprint("(or press 🅾️ to start over)",84,7,1,63)

 cprint("press ❎ for the player editor",120,7,1,63)

-- game
else

if py<360 then
 for i=0,0.5,0.5 do
  local s=worldtime/24000+0.75+i
  local y=32+sin(s)*24
  if(y<32)circfill(64-cos(s)*71,y,7)
 end

 bg(cam_x/4,28-cam_y/4)
end

local e,selectedcraft,d,hpy,l,r,u,f=cam_y\1,0,120,12+(php_max-20)\200*8,cam_x\8-1,cam_x\8+17,cam_y\8-1,cam_y\8+18

camera(cam_x*0.75%128,e)

for y=0,5 do
 local y28=y*128
 map(96,bgs[y],0,296+y28,32,16)
end

camera(cam_x,e)

bigmap()

for iy=u,f do
 for ix=l,r do
  if fmget(ix,iy,6) then
   for p=1,#around,2 do
    local wall=mget(ix+around[p],iy+around[p+1])
    if fget(wall,2) then
     spr(wall,ix*8,iy*8)
     break
    end
   end
  end
 end
end

map()

for iy=u,f do
 for ix=l,r do

  -- treetops
  local tile=mget(ix,iy)
  if tile==82 and mget(ix,iy-1)~=82 then

   local y=iy
   repeat
    y+=1
   until mget(ix,y)~=82
   local s,w,o,b=142,2,4,mget(ix,y+1)
   if(b==6)s=137w=3o=8
   if(b==10)s=140

   spr(s,ix*8-o,iy*8-16,w,2)

  -- lights
  elseif fget(tile,7) then
   local px,py=ix*8+4,iy*8+4
   add(lights,{px,py})
   if(rnd"400"<1 and not invopen)splat(px,py,7,0)

  end

 end
end

smolmap()

if(digging)spr(192+pdigt/hiuse,actx\1*8,acty\1*8)

for _ENV in all(items) do
 sspr(id%16*8,id\16*8,8,8,x-2,y-2,4,4)
end

-- draw mobs
for _ENV in all(mobs) do

 if(palette)pal(split(palette,":"))

 if(host)line(x,y,host.x,host.y,1)

 if rspr then
  rotspr(x,y,ang,sprx,spry,w,false,scale)
 else
  local sc=scale*4

  sspr(ispr\1%16*8,ispr\16*8,w*8,h*8,x-w*sc,y-h*sc,w*2*sc,h*2*sc,iflip)
  if(id=="kingslime")spr(206,x-8,y-h*sc-5.5+(ispr==233 and sc/2 or 0),2,1)
 end

    if(palette)respal()

end

for _ENV in all(projectiles) do
 mset(1,1,bulletsprite)
 rotspr(x,y,atan2(yv,xv)+0.5,1.5,1.5,1)
end

-- player
if not pdead and (piframes==0 or t%4<2) then
local pf=flr(pswing~=0 and
5+(lastitem.usetime-pswing)/lastitem.usetime*3%3
or pair and 3 or pxv==0
and 1 or 1+px/8%2)
spr(127+pf,px-4,py-4,1,1,
pflip)

if(saturn)sspr(96,92,8,4,px-4,py-split"7,6,7,7,7,6,5"[pf],8,4,pflip)

end

if pswing>0 then
 mset(1,1,swingitem.id)
    local sc=swingitem.scale
    if swingitem.type=="ranged" then
     pangle%=1
     local vf=pangle<=0.75 and pangle>0.25
     rotspr(px+cos(pangle)*8*sc,py+sin(pangle)*8*sc,(vf and 0.5 or 0)-pangle,1.5,1.5,1,vf,sc)
    else
  rotspr(px+wxo,py+wyo,atan2(wyo,wxo)-(pflip and 0.375 or 0.625),1.5,1.5,1,pflip,sc)
    end

end

for _ENV in all(parts) do
 if li<30 then
  pset(x,y,c)
 else
  circfill(x,y,1,c)
 end
end

camera()

-- inventory
for id,i in next,inventory do

 draw_item(i.id,(invopen or id==invsel) and 116 or (116+(id-invsel)^2/2),(id-invsel)*13+64,invside==1 and id==invsel and not hoveritem,i.amount)

end

if(hoveritem)draw_item(hoveritem.id,102,64,true,hoveritem.amount)

-- craft
if invopen then

 bprint(pdef.." defence",40,hpy)

 pal(split"1,2,3,4,5,6,7,8,9,10,11,1,15")
 local trash=trashslot or {}
 draw_item(trash.id,116,129,false,trash.amount)

 -- recipe
 selectedcraft=craftable[craftsel]
 if selectedcraft then
  for id,i in next,selectedcraft[2] do
   draw_item(i[1],4+12*id,64,false,i[2])
  end
  selectedcraft=selectedcraft[1][1]
 end

 -- item
 for id,i in next,craftable do
  local out=craftable[id][1]

  draw_item(out[1],2,(id-craftsel)*13+64,invside==0 and id==craftsel and avail,out[2])

 end

end

for i=20,php_max+19,20 do
 pal(split(i<=php+19 and "15,2,4" or "2,2,2"))
 sspr(98,80,9,9,i*0.4%80-6,i\220*8+1)
end 
bprint(flr(php).."/"..php_max,2,hpy)

if bosshp>0 then
 rectfill(14,120,14+bosshp/bossmax*100,126,15)
 rect(14,120,114,126,5)
 cprint(ceil(bosshp).."/"..bossmax,121,11)
end
if invopen and #inventory>0 then
 cprint(invside<1 and "crafting" or "inventory",121)
 if(invside==0 or invside==1)cprint(avail and tilenames[(hoveritem and hoveritem.id) or (invside>0 and inventory[invsel] and inventory[invsel].id) or selectedcraft] or "need more materials",44,11,6,67)
end
if pdead then
 cprint("you were slain",60,11,15)
 if(pdiet<=0)cprint("jump to respawn",68,11,15)
end
for i in all(lights) do
 d=min(dist(i[1]-px,i[2]-py),d)
end
pal(split(palettes[min(mid(1,d/8-6,5)\1,max(mid(1,py/24-12,5)\1,timelight))]),1)
pal(14,split"12,140,1,129,0"[timelight],1)
end
if(mouse)sspr(88,90,5,6,msx,msy)
end

-->8
function genprint(t,t2)
pal(split"130,132,4,9,10,5,134,131,3,139,7,1,140,12,136,0",1)
cls()
cprint(t,62)
cprint(t2 or "",110)
flip()
end
function generate()
bigmap()
local walls,worlddir,ry,ra,tunnel,dirttile,surfacecaves,crystals,ores
=split",66,67,,,,71,,,,66,76",rnd()<.5,30,0,0,2,0,0,0
function maketunnel(s)
for ix=-s,s do
for iy=-s,s do
local r=mget(cx+ix,cy+iy)
if(not fget(r,2))mset(cx+ix,cy+iy,cy<60 and walls[r] or 0)
end
end
end
genprint"sculpting the land..."
for ix=0,255 do
ra=mid(-0.22,ra+rnd"0.2"-0.1,0.22)
ry+=sin(ra)*(ix-128)/64
if ry<20 or ry>37 then
ra,ry=0,mid(20,ry,37)
end
if rnd"50"<1 and tunnel<=0 then
tunnel=6+rnd"8"\1
end
for iy=0,127 do
js,cs=ix<78+rnd"7",ix>178-rnd"7"
if(worlddir)js,cs=cs,js
if iy>ry+10 then
mset(ix,iy,js and 7 or 3)
elseif iy>=flr(ry) then
dirttile=cs and 11 or js and 7 or 2
mset(ix,iy,dirttile)
end
end
if tunnel>0 then
for i=1,5 do
mset(ix,ry-i,i>3 and dirttile or walls[dirttile])
end
tunnel-=1
end
end
for i=0,30 do
a,cx,cy,s=rnd(),rnd"256",50+i/2+rnd(78-i/2),1+rnd"2"
for l=0,10+rnd"80" do
av=-0.0833+rnd"0.1667"
a+=av
cx,cy=cx+cos(a),cy+sin(a)
maketunnel(s-rnd"2")
end
end
repeat
ix,iy=20+rnd"216",0
repeat
iy+=1
dirttile=mget(ix,iy)
valid=dirtitle==2 or dirttile==7 or dirttile==11
until valid or iy>32
if valid then
r=7+rnd"4"
for y2=-r,r do
x2=flr(sqrt(abs(y2*y2-r*r)))
for ox=-x2,x2 do
mset(ix+ox,iy+y2+3,dirttile)
end
end
xo=sgn(rnd"-1")
ca,cx,cy=0.5-0.25*xo,ix+xo*r,iy
for l=0,80+rnd"40" do
ca=mid(0.25,ca-0.125+rnd"0.25",0.75)
cx+=cos(ca+0.25)
cy+=sin(ca+0.25)
maketunnel"1"
end
surfacecaves+=1
end
until surfacecaves>=4
genprint"digging corrupt chasms..."
repeat
x,y=rnd"256",0
repeat
y+=1
until mget(x,y)==11 or y>40
if y<=37 then
for l=2,30+rnd"20" do
x+=-1+rnd"2"
for ix=-3,3 do
for iy=-3,3 do
mset(x+ix,y+iy+l,((abs(ix)>=2 or iy>=2) and mget(x+ix,y+iy+l)~=76) and 12 or 76)
mset(x,y+l,77)
end
end
end
end
chasms=0
for i=0,32767 do
if mget(i%256,i\256)==77 then
chasms+=1
end
end
until chasms>=3
genprint"hiding treasure..."
for ix=0,255 do
for iy=0,127 do
if (mget(ix,iy)==2 or mget(ix,iy)==7 or mget(ix,iy)==11) and not fmget(ix,iy-1,0) then
mset(ix,iy,mget(ix,iy)-1)
if rnd"2"<1 then
tree(ix,iy)
end
end
end
end
repeat
ix,iy=rnd"256",60+rnd"58"
if mget(ix,iy)==0 and fmget(ix,iy+1,0) then
mset(ix,iy,9)
crystals+=1
end
until crystals>=20
repeat
ix,iy,set=rnd"256",ores*0.6+rnd"38"
for i=-3,iy/20+rnd"3" do
ix+=-1+rnd"2"
iy+=-1+rnd"2"
if fmget(ix,iy,0) and mget(ix,iy-1)<82 then
mset(ix,iy,19+ores/46)
set=true
end
end
if(set)ores+=1
until ores>=180
end

-->8
function addmob(id,sx,sy,override,host)
for k,i in next,stats do
s=split(i,"|")
if(s[1]==id)break
end
if s and (#mobs<8 or override) then
local mob=setmetatable({id=id,x=sx,y=sy,host=host,irnd=rnd()},env)
do local _ENV,s,unpack=mob,s,unpack
t,xv,yv,ang,iframes,v,va,dashstate,scale=0,0,0,0,0,0,0,true,1
_,colour,hp,damage,defence,
drop,ai,knockback,vmod,
angry,rspr,sprx,spry,
w,h,palette,phaseswitch,scale
=unpack(s)
hpmax,ispr,angry,rspr,scale=hp,sprx,s[10]==1,s[11]==1,scale or 1
end
add(mobs,mob)
end
end

function additem(id,x,y,amount)
add(items,setmetatable({id=id,amount=amount or 1,x=x,y=y,xv=-0.3333+rnd"0.6667",yv=-1,timer=60},env))
end

function add_inventory(item,pos)
add(inventory,setmetatable(item,env),pos or #inventory+1)
end

function bprint(t,x,y,c1,c2)
for ix=-1,1 do
for iy=-1,1 do
?t,x+ix,y+iy,c2 or 6
end
end
?t,x,y,c1 or 11
end

function cprint(t,y,c1,c2,x)
bprint(t,(x or 65)-#tostr(t)*2,y,c1,c2)
end

function updaterecipes()
avail,craftable=true,{}
for i in all(recipes) do
s,cancraft=i[1][3]
for ix=-3,3 do
for iy=-2,1 do
if not s or mget(px/8+ix,py/8+iy)==s then
cancraft=true
end
end
end
for r in all(i[2]) do
local a=r[2] or 1
for slot in all(inventory) do
if slot.id==r[1] then
a-=slot.amount
end
end
if(a>0)cancraft=false
end
if(cancraft)add(craftable,i)
end
end

function spawnplayer(hp)
bigmap()
php,px,py,pxv,pyv,piframes,pdead=hp or php_max,1024,0,0,0,60
repeat
py+=8
until fmget(px/8,py/8,0)
py-=4
end

function bigmap()
poke(0x5f56,0x80,0)
end

function smolmap()
poke(0x5f56,0x20,128)
end

function tospr(str,w,x,y)
for i=0,#(str or "")-2 do
sset(x+i%w,y+i\w,tonum("0x"..str[i+1]))
end
end

function loadplayer(pstr)
local plr=split(pstr,"|",false)
local hp=split(plr[1])
pgfx,inventory,php,php_max,phurt,orbsmash,worldtime=plr[3] or "",{},unpack(hp)
if(type(php)=="string")run()
phurt,orbsmash,worldtime=phurt or 0,orbsmash or 0,worldtime or 6000
for i in all(split(plr[2])) do
if #i<10 then
local it,am=unpack(split(i,":"))
add_inventory{id=it,amount=am}
end
end
end

function _reload()
reload()
tospr(pgfx,56,0,64)
tospr("66666666666666666666666666666666666666666666666666666666666666666",8,24,64)
end

function setspawns(tiles,mobs)
for i in all(split(tiles)) do
spawns[tonum(i)]=mobs
end
end

function splat(xp,yp,cp,am)
for i=0,am or 3 do
local _ENV=setmetatable({},env)
x,y,xv,yv,li,c=xp,yp,-1+rnd"2",-rnd"1.5",60-rnd"20",cp
add(parts,_ENV)

end
end

function tree(ix,iy)
local th=4+rnd"5"
for y=2,th+2 do
if mget(ix,iy-y)~=0 then
return
end
end
for y=2,th do
mset(ix,iy-y,82)
end
mset(ix,iy-1,83)
end

function door(bx,by,b,fl)
if pxv*fl>0 and fget(b,0) then
sfx"4"
mset(bx,by,b+1)
elseif pxv*fl<0 and not fget(b,0) then
sfx"4"
mset(bx,by,b-1)
end
end

function loop(a,l)
return a<1 and #l or a>#l and 1 or a
end

function break_tile(actx,acty,tile)
sfx"4"
local ty,c=-1,tonum(split"3,3,7,6,3,2,2,,15,3,3,1,6,3,5,1,5,6,3,7,7,5,6,,,,9,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,2,,0,12,15,0,11,8,,,,2,12,7,3,2,,,3,3"[tile])or 5
if fget(tile,4) then
ty=0
else
mset(actx,acty,0)
local dropitem=drops[tile] or tile
if(tile==77)dropitem=48+orbsmash%3 orbsmash+=1mset(actx,acty,76)
if(dropitem==50)additem(51,a8x,a8y,100)
additem(dropitem,a8x,a8y)
splat(a8x,a8y,c)
end

-- break supported tiles
while fmget(actx,acty+ty,4) do
local b=mget(actx,acty+ty)
additem(drops[b] or b,a8x,a8y+ty*8)
splat(a8x,a8y+ty*8,c,1)
mset(actx,acty+ty,0)
ty-=1
end
-- trees drop saplings
if tile==83 then
for i=0,rnd"2" do
additem(27,a8x,a8y)
end
end
end

function respal()
pal()
palt"0b0000000000000010"
end

function draw_item(id,x,y,sel,am)

if(y<=0or y>141)return

if sel then
pal(split"1,2,3,4,5,6,7,8,9,10,11,4,5,14,15,0")
sspr(88,80,10,10,x-1,y-14,12,12)
else
sspr(88,80,10,10,x,y-13)
end
respal()
spr(id or -1,x+1,y-12)
if(am and am>1)print(am>=1000 and (am\1000).."K" or am,x,y-8,11)

end

function ssfx(i)
sfx(split(i)[1],-1,split(i)[2]*8,8)
end

function add_projectile(xp,yp,a,v,d,s,p)
local _ENV=setmetatable({},env)
x,y,xv,yv,damage,bulletsprite,pierce=xp,yp,cos(a)*v,sin(a)*v,d,s,p or 1
add(projectiles,_ENV)
end

function fmget(x,y,f)
return fget(mget(x,y),f)
end

function bg(x,y)
 map(5,0,-(x%512),y,80,18)
end

-->8
function rotspr(x,y,rot,mx,my,w,flip,scale)
scale=scale or 1
w*=scale*4
if(flip)rot=-rot
local cs,ss=cos(rot)*.125/scale,sin(rot)*.125/scale
local sx,sy,hx,halfw=mx+cs*-w,my+ss*-w,flip and -w or w,-w
for py=y-w,y+w do
tline(x-hx,py,x+hx,py,sx-ss*halfw,sy+cs*halfw,cs,ss)
halfw+=1
end
end

function dist(dx,dy)
local maskx,masky=dx>>31,dy>>31
local a0,b0=(dx+maskx)^^maskx,(dy+masky)^^masky
return a0>b0 and a0*0.9609+b0*0.3984 or b0*0.9609+a0*0.3984
end