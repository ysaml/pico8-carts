
function dobuls(arr)
   for s in all(arr) do
		s.x += s.sx
		s.y += s.sy

      s.dx, s.dy = s.x + s.w / 2, s.y + s.h / 2
      if s.y < -8 or s.y > 120 or s.x < -8 or s.x > 128 then
         del(arr, s)
      end
   end
end

function patshoot(en, pat, pang)
   if abs(pang) == 99 then
      pang = atan2(pl.y - en.y, pl.x - en.x)
   end

   local mybuls = makepat(pat, pang, en.name)

   for b in all(mybuls) do
      add(en.bulq, b)
   end
end

function dobulq(en)
   for b in all(en.bulq) do
      if b.wait <= 0 then
         b.x += en.x
         b.y += en.y
         b.sx,b.sy= sin(b.ang) * b.spd,cos(b.ang) * b.spd 
         function b:take_damage()
            del(en_bullets, b)
         end
         add(en_bullets, b)
         del(en.bulq, b)
      else
         b.wait -= 1
      end
   end
end

function makepat(pat, pang, en)
   sfx(0)
   local mypat, ret = pats[pat], {}
   local patype, p2, p3, p4, p5, p6, p7, p8, p9 = unpack(mypat)
   if patype == "base" then
      add(
         ret, {
            name = en,
            x = 0,
            y = 0,
            w = 8,
            h = 8,
            a_fr = 73,
            ang = pang,
            spd = p2,
            ani = { 73, 72 },
            wait = 0,
            sz = 4
         }
      )
	elseif patype == "some" then
		if rnd() < p3 then
			ret = makepat(p2, pang,en)
		end
	elseif patype == "sprd" then
		for i = p3 - 1, p4 - 1 do
			local rndw, rnds = flr(rnd(p7)), rnd(p6)
			for p in all(makepat(p2, pang,en)) do
				p.spd += p9 or 0
				if p8 == 2 then
					--burst
					p.ang += (rnd(2) - 1) * p5
					p.wait += rndw
					p.spd += rnds
				else
					--spread
					p.spd += i * p6
					p.wait += i * p7
					if i > 0 and p8 > 0 then
						--mirror
						local copyp = shallow_copy(p)
						copyp.ang += i * -p5
						add(ret, copyp)
					end
					p.ang += i * p5
				end
				add(ret, p)
			end
		end
	elseif patype == "comb" then
		for i = 2, 5 do
			if mypat[i] > 0 then
				for p in all(makepat(mypat[i], pang,en)) do
					add(ret, p)
				end
			end
		end
	end

   if (#ret > 15) shake = 5
   return ret
end