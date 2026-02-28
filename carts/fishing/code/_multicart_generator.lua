function _init()
 cartdata("fishing_save")
 local size,seed=mid(1,flr(dget(10)),3),flr(dget(11))
 if seed<=0 then seed=flr(rnd(32767)) end

 init_world_gen(size,seed)
 local used=save_world_state() or 0

 dset(0,1)
 dset(1,size)
 dset(3,world_seed)
 dset(4,used>0 and 1 or 0)
 dset(5,used)
 dset(6,1)
 dset(10,0)
 dset(11,0)

 load("fishing")
end

function _update60()
end

function _draw()
 cls(0)
 print("generating world...",28,60,7)
end
