local cycle

-- Manual focus changes start a fresh cycle, even within the same app.
hl.on("window.active", function(w)
	if cycle and (not w or w.stable_id ~= cycle.last) then
		cycle = nil
	end
end)

local function eligible(w)
	if not w.workspace or w.workspace.special or (w.hidden and not w.group) then
		return false
	end
	for _, tag in ipairs(w.tags) do
		if tag == "skip-cycle*" or tag == "skip-cycle" then
			return false
		end
	end
	return w.accepts_input or w.group ~= nil
end

return function(exec, class)
	local target = (class or exec):lower()
	local active = hl.get_active_window()
	local continuing = cycle and cycle.class == target and active and active.stable_id == cycle.last
	local windows = {}

	for _, w in ipairs(hl.get_windows({ mapped = true })) do
		if w.class:lower() == target and eligible(w) then
			continuing = continuing and cycle.ranks[w.stable_id] ~= nil
			windows[#windows + 1] = w
		end
	end

	if #windows < 2 then
		cycle = nil
		if not windows[1] then
			hl.exec_cmd(exec)
		elseif windows[1] ~= active then
			hl.dispatch(hl.dsp.focus({ window = windows[1] }))
		end
		return
	end

	-- Focus changes reorder history. Snapshot all ranks together, never the handles.
	local ranks = continuing and cycle.ranks or {}
	if not continuing then
		for _, w in ipairs(windows) do
			local rank = w.focus_history_id
			ranks[w.stable_id] = rank >= 0 and rank or math.huge
		end
	end

	table.sort(windows, function(a, b)
		local x, y = ranks[a.stable_id], ranks[b.stable_id]
		if x == y then
			return a.stable_id < b.stable_id
		end
		return x < y
	end)

	local nextWindow = windows[1]
	for i, w in ipairs(windows) do
		if w == active then
			nextWindow = windows[i % #windows + 1]
			break
		end
	end
	hl.dispatch(hl.dsp.focus({ window = nextWindow }))
	cycle = { class = target, last = nextWindow.stable_id, ranks = ranks }
end
