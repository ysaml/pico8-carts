menu_i=1
size_i=1
mode="main"

function _init()
 cartdata("fishing_save")
end

function has_valid_save()
 return dget(0)==1 and dget(4)==1
end

function _update60()
 if mode=="main" then
  if btnp(2) then menu_i=max(1,menu_i-1) end
  if btnp(3) then menu_i=min(2,menu_i+1) end
  if btnp(5) then
   if menu_i==1 then
    mode="size"
   elseif has_valid_save() then
    dset(6,1)
    load("fishing")
   end
  end
 else
  if btnp(2) then size_i=max(1,size_i-1) end
  if btnp(3) then size_i=min(3,size_i+1) end
  if btnp(4) then mode="main" end
  if btnp(5) then
   dset(10,size_i)
   dset(11,flr(rnd'32767'))
   load("fishing_generator")
  end
 end
end

function _draw()
 cls(0)
 print("fishing",54,22,7)
 if mode=="main" then
  local c1=menu_i==1 and 10 or 7
  local c2=has_valid_save() and (menu_i==2 and 10 or 7) or 5
  print("new game",44,52,c1)
  print("load game",44,62,c2)
  print("x select",42,112,6)
 else
  local c1=size_i==1 and 10 or 7
  local c2=size_i==2 and 10 or 7
  local c3=size_i==3 and 10 or 7
  print("world size",42,48,7)
  print("small",50,60,c1)
  print("medium",48,70,c2)
  print("large",50,80,c3)
  print("o back  x start",26,112,6)
 end
end
