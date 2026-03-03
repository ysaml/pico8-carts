--terrain generation no noise!
--by jolly


--main

integer_list = {}
color_list = {}
size = 200
--srand(1)

-- make random numbered list
function create_list()

for y=0,size do
 integer_list[y] = {} 
for x=0,size do
    integer_list[y][x] = flr(rnd(16)) + .5
 
 if flr(rnd(200)) == 1 then
 integer_list[y][x] = 100
 end
   
    end
end

end


--noise using averages
function noise(terrain,times)

times = times or 1

for i=1,times do
for y=1,size-1 do
for x=1,size-1 do
    terrain[y][x] = 
    flr((terrain[y-1][x-1]
    +terrain[y-1][x]
    +terrain[y-1][x+1]
    +terrain[y][x-1]
    +terrain[y][x+1]
    +terrain[y+1][x-1]
    +terrain[y+1][x]
    +terrain[y+1][x+1]) / 8)
end
end
end

end

function write_list()

for y=0,size-50 do
 for x=0,size-50 do
  pset(x,y,integer_list[y+10][x+10])
 end
end

end

function _init()

cls()
create_list()
noise(integer_list,3)
recolor(integer_list)
write_list()
rect(0,0,127,127,12)

end

function _update()

--see memory:
--print(stat(0),10,10,0)

if btnp(4) then
cls()
create_list()
noise(integer_list,3)
recolor(integer_list)
write_list()
rect(0,0,127,127,rnd(16)+1)
end

end

function recolor(terrain)

local color_list = 
{1,1,12,12,11,3,4,5,
6,6,7,7,7,7,7} 

for y=0,size do
for x=0,size do
    terrain[y][x] = 
    color_list[terrain[y][x]]
end
end

end