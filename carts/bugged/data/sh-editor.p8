pico-8 cartridge // http://www.pico-8.com
version 41
__lua__

--show cursor
--move the cursor
--backspace

function _init()
	--- customize here ---

	#include shmup_enlib.txt
	#include shmup_brains.txt
	#include shmup_brains_meta.txt
	#include data.txt
	file = "data.txt"
	arrname = "data"
	#include en_data.txt
	----------------------
	en_data = data[1] or {}
	en_type = 1
	debug = {}
	msg = {}
	selbrain = 1
	width = 4
	height = 4
	_drw = draw_map
	_upd = update_map
	hovering = false
	menuitem(1, "export", export)

	reload(0x0, 0x0, 0x2000, "../sh-bug.p8")
	reload(0x1000, 0x1000, 0x2000, "../sh-bug.p8")
	wave = 1
	selected = 1
	curx = 1
	cury = 1
	scrolly = 0
	scrollx = 0
	scroll = 0
	xscroll = 0
	selbrain = 1
	poke(0x5f2d, 1)
	enemies = {}
	t = 0
	lastmouse_y = 0
	lastmouse_x = 0
	cmdlist = {
		"hed",
		"wai",
		"asp",
		"got",
		"fir",
		"adr",
		"clo",
		"flw",
		"lop"
	}

	player = {
		x = 64,
		y = 110
	}
end

function _draw()
	_drw()

	if #msg > 0 then
		bgprint(msg[1].txt, 64 - #msg[1].txt * 2, 2, 14)
		msg[1].t -= 1
		if msg[1].t <= 0 then
			deli(msg, 1)
		end
	end

	-- debug --
	-- cursor(64, 64)
	-- color(8)
	-- debug[2] =52
	-- for txt in all(debug) do
	-- 	print(txt)
	-- end
end

function _update60()
	t += 1
	dokeys()
	domouse()
	mscroll = stat(36)
	--debug[3] = selected
	_upd()
end

function dokeys()
	if stat(30) then
		key = stat(31)
		if key == "p" then
			poke(0x5f30, 1)
		end
	else
		key = nil
	end
end

function domouse()
	mousex = stat(32)
	mousey = stat(33)

	if stat(34) == 0 then
		clkwait = false
	end
	clkl = false
	clkr = false
	if not clkwait then
		if stat(34) == 1 then
			clkl = true
			clkwait = true
		elseif stat(34) == 2 then
			clkr = true
			clkwait = true
		end
	end
	--debug[1]=clkl
	--debug[2]=clkr
end
-->8
--draw

function draw_map()
	cls(12)

	fillp(▒)

	for i = 1, 6 do
		for x = 1, 6 do
			rectfill(i * 16, x * 16, i * 16 + 7, x * 16 + 7, 13)
		end
	end
	for i = 1, 6 do
		for x = 1, 6 do
			rectfill(i * 16 + 10, x * 16 + 10, i * 16 + 13, x * 16 + 13, 13)
		end
	end
	rectfill(63, 12, 64, 109, 1)
	fillp()
	local x = flr(mousex / width) * width
	local y = flr(mousey / height) * height

	spr(13, x, y)
	local c = 1
	if not hovering then
		for a in all(data[wave]) do
			local ensp = en_spr[a[1]]
			if selected == a then
				--po(c, a[2]-3,a[3]-5,0)
				outline_sprite(ensp[1], a[2], a[3], 8)
			else
				outline_sprite(ensp[1], a[2], a[3], 0)

				--	po(c, a[2]-3,a[3]-3,0)
			end

			--rectfill(schx,schy,schx+16,schy+16,8)
			c += 1
		end
	else
		for e in all(enemies) do
			drawobj(e)
			if overlay and e == protag then
				local myang = e.ang
				if e.spd < 0 then
					myang -= -0.5
				end
				local ox = sin(myang)
				local oy = cos(myang)

				local ox1 = e.x + ox * 12
				local oy1 = e.y + oy * 12

				pset(e.x, e.y, 11)
				line(
					ox1, oy1,
					ox1 + ox * 8 * abs(e.spd),
					oy1 + oy * 8 * abs(e.spd), 11
				)
			end
		end

		-- temp muzzle flashes
		for m in all(muzz) do
			m.r -= 1
			if m.en then
				circfill(m.en.x + 2, m.en.y + 2, m.r, 7)
			end
			if m.r <= 0 then
				del(muzz, m)
			end
		end
	end
	local x = 12
	local y = 0
	local ct = 0
	local index = 1
	local offset = -10
	for e in all(en_spr) do
		if (ct%4 == 0) then 
		 y += 14
		 x = 12
		end
		if en_type == index then
			rectfill(x - 2, 98 + offset+y, x + 9, 109 + offset+y, rnd({ 7, 13 }))
		else
			rectfill(x - 2, 98 + offset+y, x + 9, 109 + offset+y, 13)
			fillp()
		end
		ct += 1
		outline_sprite(e[1], x, 100 + offset+y, 0)
		x += 14
		index += 1
	end
	local xoff = flr(sin(time()/4)*40)
	if xoff > 16 then
		player.sp = 3
	elseif xoff < -16 then
		player.sp = 1
	else 
		player.sp = 2
	end
	outline_sprite(player.sp, player.x+xoff, player.y, 0)
	po("wave " .. wave, 2, 2, 0)
	po("selected \nbrain " .. selbrain, 2, 10, 0)
	po("#enemies " .. #data[wave], 2, 30, 0)
	--po("brain " .. selbrain, 2, 10, 0)
end

function draw_table()
	cls(2)
	--spr(0,0,0,16,16)

	if menu then
		for i = 1, #menu do
			for j = 1, #menu[i] do
				local mymnu = menu[i][j]
				local c = mymnu.c or 13
				if i == cury and j == curx then
					c = 7
					if _upd == upd_type then
						c = 0
					end
				end

				bgprint(mymnu.w, mymnu.x + scrollx, mymnu.y + scrolly, 13)
				bgprint(mymnu.txt, mymnu.x + scrollx, mymnu.y + scrolly, c)
			end
		end
	end

	if _upd == upd_type then
		local mymnu = menu[cury][curx]

		local txt_bef = sub(typetxt, 1, typecur - 1)
		local txt_cur = sub(typetxt, typecur, typecur)
		local txt_aft = sub(typetxt, typecur + 1)
		txt_cur = txt_cur == "" and " " or txt_cur

		if time() * 2 % 1 < 0.5 then
			txt_cur = "\^i" .. txt_cur .. "\^-i"
		end

		local txt = txt_bef .. txt_cur .. txt_aft
		bgprint(txt, mymnu.x + scrollx, mymnu.y + scrolly, 7)
	end

	--[[
 for i=1,#data do
  for j=1,#data[i] do
   bgprint(data[i][j],2+18*j,2+8*i,7)
  end
 end
 ]]
end
function po(t, x, y, c)
	?"\^i" .. t, x, y, c
	?t, x, y, 7
end

function outline_sprite(n, x, y, col)
	-- reset palette to col_outline
	col = col or 7
	for c = 1, 15 do
		pal(c, col)
	end
	-- draw outline
	spr(n, x + 1, y)
	spr(n, x - 1, y)
	spr(n, x, y + 1)
	spr(n, x, y - 1)

	-- reset palette
	pal()
	-- draw final sprite
	spr(n, x, y)
end
-->8
--update

function update_map()
	refresh_map()

	if btnp(⬅️, 1) then
		en_type -= 1
	end

	if btnp(➡️, 1) then
		en_type += 1
	end
	if btnp(⬆️, 1) then
		wave += 1
		selected = nil
	end
	if btnp(⬇️, 1) then
		wave -= 1
		selected = nil
	end
	wave = mid(1, wave, #data)
	en_type = mid(1, en_type, #en_spr)
	local x = flr(mousex / width) * width
	local y = flr(mousey / height) * height
	for a in all(data[wave]) do
		if x == a[2] and y == a[3] then
			selected = a
			if #enemies < 1 then
				reseten(a)
			end
			hovering = true

			break
		else
			hovering = false
			selected = nil
		end
	end

	if selected != nil then 
		-- insert the brain to the enemy
		if btnp(4) then 
			add(msg, { txt = "brain ".."selbrain".. " inserted!", t = 90 })
			selected[4] = selbrain
		end
		if btnp(5) then 
			enemies = {}
		end
	end
	-- selbrain += mscroll
	-- selbrain = mid(1, selbrain, #brains)

	if clkl and selected == nil then
		local sch = {}
		sch[1] = en_type
		sch[2] = x
		sch[3] = y
		add(data[wave], sch)
		add(msg, { txt = "+ inserted enemy", t = 90 })
	elseif clkr and selected != nil then
		del(data[wave], selected)
		add(msg, { txt = "x removed enemy", t = 90 })
		if #data[wave] < 1 then
			selected = nil
		end
	end
	if key == "t" then
		_drw = draw_table
		_upd = update_table
	end

	doenemies()
end

function update_table()
	refresh_table()

	if key == "t" then
		_drw = draw_map
		_upd = update_map
	end

	if btnp(⬆️) then
		cury -= 1
	end
	if btnp(⬇️) then
		cury += 1
	end
	cury = (cury - 1) % #menu + 1
	cury -= mscroll
	cury = mid(1, cury, #menu)

	if btnp(⬅️) then
		curx -= 1
	end
	if btnp(➡️) then
		curx += 1
	end
	if cury < #menu then
		curx = (curx - 2) % (#menu[cury] - 1) + 2
	else
		curx = 1
	end
	local mymnu = menu[cury][curx]
	if mymnu.y + scrolly > 110 then
		scrolly -= 4
	end
	if mymnu.y + scrolly < 10 then
		scrolly += 4
	end
	scrolly = min(0, scrolly)

	if mymnu.x + scrollx > 110 then
		scrollx -= 2
	end
	if mymnu.x + scrollx < 20 then
		scrollx += 2
	end
	scrollx = min(0, scrollx)

	if btnp(❎) then
		local mymnu = menu[cury][curx]
		if mymnu.cmd == "edit" then
			_upd = upd_type
			typetxt = tostr(mymnu.txt)
			typecur = #typetxt + 1
		elseif mymnu.cmd == "newline" then
			add(data, { 0 })
		elseif mymnu.cmd == "newcell" then
			add(data[mymnu.cmdy], 0)
		end
	end

	doenemies()
end

function upd_type()
	if key then
		if key == "\r" then
			-- enter
			local mymnu = menu[cury][curx]
			poke(0x5f30, 1)
			local typeval = tonum(typetxt)
			if typeval == nil then
				if mymnu.cmdx == #en_data[mymnu.cmdy] and typetxt == "" then
					--delete cell
					deli(en_data[mymnu.cmdy], mymnu.cmdx)
					if mymnu.cmdx == 1 then
						deli(en_data, mymnu.cmdy)
					end
					_upd = update_table
					return
				end
				typeval = 0
			end

			en_data[mymnu.cmdy][mymnu.cmdx] = typeval
			_upd = update_table
			return
		elseif key == "\b" then
			--backspace
			if typecur > 1 then
				if typecur > #typetxt then
					typetxt = sub(typetxt, 1, #typetxt - 1)
				else
					local txt_bef = sub(typetxt, 1, typecur - 2)
					local txt_aft = sub(typetxt, typecur)
					typetxt = txt_bef .. txt_aft
				end
				typecur -= 1
			end
		else
			if typecur > #typetxt then
				typetxt ..= key
			else
				local txt_bef = sub(typetxt, 1, typecur - 1)
				local txt_aft = sub(typetxt, typecur)
				typetxt = txt_bef .. key .. txt_aft
			end
			typecur += 1
		end
	end

	if btnp(⬅️) then
		typecur -= 1
	end
	if btnp(➡️) then
		typecur += 1
	end
	typecur = mid(1, typecur, #typetxt + 1)
end
-->8
--tools

function bgprint(txt, x, y, c)
	print("\#0" .. txt, x, y, c)
end

function split2d(s)
	local arr = split(s, "|", false)
	for k, v in pairs(arr) do
		arr[k] = split(v)
	end
	return arr
end

function msprc(si, sx, sy)
	local _x, _y, _w, _h, _ox, _oy, _fx, _nx = unpack(myspr[si])
	rect(sx - _ox, sy - _oy, sx - _ox + _w - 1, sy - _oy + _h - 1, rnd({ 8, 14, 15 }))
end

function drawobj(obj)
	outline_sprite(cyc(flr(obj.age * 0.2), obj.ani), obj.x, obj.y, 0)
end

function cyc(age, arr, anis)
	local anis = anis or 1
	return arr[(age \ anis - 1) % #arr + 1]
end

function sortsched()
	if #sched < 2 then return end

	repeat
		local switch = false
		for i = 1, #sched - 1 do
			if sched[i][1] > sched[i + 1][1] then
				sched[i], sched[i + 1] = sched[i + 1], sched[i]
				switch = true
			end
		end
	until switch == false
end

function copylist(org)
	local ret = {}
	for k, v in pairs(org) do
		ret[k] = v
	end
	return ret
end

function dist(x1, y1, x2, y2)
	local dx, dy = x2 - x1, y2 - y1
	return sqrt(dx * dx + dy * dy)
end
-->8
--i/o
function export()
	--sortsched()

	local s = arrname .. "={"

	for x = 1, #data do
		local en_d = data[x]

		if x > 1 then
			s ..= "\","
		end
		s ..= "split2d\""
		for i = 1, #en_d do
			if i > 1 then
				s ..= "|"
			end
			for j = 1, #en_d[i]-1 do
				if j > 1 then
					s ..= ","
				end
				s ..= en_d[i][j]
			end
		end
	end
	s ..= "\"}"
	printh(s, file, true)
	add(msg, { txt = "exported!", t = 120 })
	--debug[1]="exported!"
end
-->8
--ui

function refresh_map()
	menu = {}
end

function refresh_table()
	menu = {}
	en_data = data[wave]
	for i = 1, #en_data do
		local lne = {}
		local linemax = #en_data[i]
		if i == cury then
			linemax += 1
		end
		add(
			lne, {
				txt = i,
				w = "   ",
				cmd = "",
				x = 4,
				y = -4 + 8 * i,
				c = 2
			}
		)
		for j = 1, linemax do
			if j == #en_data[i] + 1 then
				add(
					lne, {
						txt = "+",
						w = " ",
						cmd = "newcell",
						cmdy = i,
						x = -10 + 14 * (j + 1),
						y = -4 + 8 * i
					}
				)
			else
				add(
					lne, {
						txt = en_data[i][j],
						cmd = "edit",
						cmdx = j,
						cmdy = i,
						x = -10 + 14 * (j + 1),
						y = -4 + 8 * i,
						w = "   "
					}
				)
			end
		end
		add(menu, lne)
	end
	add(
		menu, {
			{
				txt = " + ",
				w = "   ",
				cmd = "newline",
				x = 4,
				y = -4 + 8 * (#en_data + 1)
			}
		}
	)
end

-->8
--enemy

function dobrain(e, depth)
	--★ remove robustness
	if braincheck(e) == false then return end
	local depth = depth or 1
	if depth > 100 then
		if #msg > 0 then
			msg[1].t = 5
		else
			add(msg, { txt = "infinite loop", t = 5 })
		end
		return
	end
	-- robustness code end

	local mybra = brains[e.brain]
	local quit = false
	if e.bri < #mybra then
		local cmd = mybra[e.bri]
		local par1 = mybra[e.bri + 1]
		local par2 = mybra[e.bri + 2]
		if cmd == "hed" then
			--set heading / speed
			e.ang = par1
			e.spd = par2
			e.aspt = nil
			e.flw = false
		elseif cmd == "wai" then
			--wait x frames
			e.wait = par1
			e.dist = par2
			quit = true
		elseif cmd == "asp" then
			--animate speed
			e.aspt = par1
			e.asps = par2
		elseif cmd == "adr" then
			--animate direction
			e.adrt = par1
			e.adrs = par2
			e.flw = false
		elseif cmd == "got" then
			--goto
			e.brain = par1
			e.bri = par2 - 3
		elseif cmd == "lop" then
			--loop
			e.loop = e.loop and e.loop + 1 or 1
			if e.loop < par1 then
				e.bri = par2 - 3
			else
				e.loop = 0
			end
		elseif cmd == "fir" then
			--fire
			firebul(e, par1, par2)
		elseif cmd == "clo" then
			--clone
			for i = 1, par1 do
				local myclo = copylist(e)
				myclo.wait += i * par2
				myclo.bri += 3
				add(enemies, myclo)
			end
		elseif cmd == "flw" then
			--follow
			e.flw = true
			e.flws = par1
			--par2??
		else
			--★ extra robustness
			return
		end
		e.bri += 3
		if quit then return end
		dobrain(e, depth + 1)
	end
end

function doenemies()
	for e in all(enemies) do
		if e.wait > 0 then
			e.wait -= 1
		elseif e.dist <= 0 then
			dobrain(e)
		end

		if e.flw then
			local diff = atan2(player.y - e.y, player.x - e.x) - e.ang
			if abs(diff) > 0.5 then
				diff -= sgn(diff)
			end

			e.ang += mid(-e.flws, diff, e.flws)

			if dist(player.x, player.y, e.x, e.y) < 25 then
				e.flw = false
			end
			e.ang = e.ang % 1
		end

		if e.aspt then
			e.spd += e.asps
			if abs(e.aspt - e.spd) < abs(e.asps) then
				e.spd = e.aspt
				e.aspt = nil
			end
		end
		if e.adrt then
			e.ang += e.adrs
			if abs(e.adrt - e.ang) < abs(e.adrs) then
				e.ang = e.adrt
				e.adrt = nil
			end
		end

		e.sx = sin(e.ang) * e.spd
		e.sy = cos(e.ang) * e.spd
		e.dist = max(0, e.dist - abs(e.spd))

		e.x += e.sx
		e.y += e.sy

		e.age += 1

		if not onscreen(e) then
			del(enemies, e)
		end
	end
end

function reseten(e)
	t = 0
	enemies = {}
	e[4] = e[4]  or selbrain
	local selmeta = meta[e[4]]
	spawnen(e[1], e[2], e[3])
	newtrails = {}
end

function spawnen(eni, enx, eny)
	local en = enlib[eni]
	--  local x = 2
	--  for i in all(en) do
	--       debug[x]=i
	--       x+=1
	--  end
	add(
		enemies, {
			x = enx,
			y = eny,
			ani = en,
			sx = 0,
			sy = 0,
			ang = 0,
			spd = 0,
			brain = selected[4],
			bri = 1,
			age = 0,
			flash = 0,
			hp = 1,
			wait = 0,
			dist = 0
		}
	)
end

function braincheck(e)
	if brains[e.brain] == nil then
		if #msg > 0 then
			msg[1].t = 5
		else
			add(msg, { txt = "bad brain " .. e.brain, t = 5 })
		end
		return false
	end

	local mybra = brains[e.brain]
	if e.bri < 1 then
		if #msg > 0 then
			msg[1].t = 5
		else
			add(msg, { txt = "brain command index < 1", t = 5 })
		end
		return false
	elseif e.bri < #mybra then
		local cmd = mybra[e.bri]
		local found = false
		for c in all(cmdlist) do
			if c == cmd then
				found = true
			end
		end
		if found == false then
			if #msg > 0 then
				msg[1].t = 5
			else
				add(msg, { txt = "bad command " .. cmd, t = 5 })
			end
			return false
		end
	end

	return true
end

function firebul(_en, par1, par2)
	add(
		muzz, {
			en = _en,
			r = 8
		}
	)
end

function onscreen(obj)
	if obj.x < -8 then return false end
	if obj.y < -8 then return false end
	if obj.x > 136 then return false end
	if obj.y > 136 then return false end
	return true
end

__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
0000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
