-- The device account watcher publishes cached readings immediately and
-- refreshes them every five minutes, including while Settings is closed.
local agents = require("@account/agents")
local AgentMark = require("@ds/agent_mark")
local HoverCard = require("@ds/hover_card")
local ProviderCard = require("@ds/provider_card")
local locale = require("@ds/locale")

type Window = { used: number, resets: number? }
type Meter = {
	key: string,
	name: string,
	mark: string?,
	rolling: Window?,
	week: Window,
	month: Window?,
	error: string?,
}

local meters = ui.computed(function(): { Meter }
	local out: { Meter } = {}
	for harness, accounts in agents.on_device:get()[""] or {} do
		for _, account in accounts do
			local go = harness == "opencode" and account.provider == "opencode-go-usage"
			if not go and not account.active then
				continue
			end
			local rolling, week, month = nil, nil, nil
			for _, w in account.windows or {} do
				if w.label == "Week" or w.label == "Weekly" then
					week = w
				elseif w.label == "5h" or w.label == "Session" then
					rolling = w
				elseif w.label == "Month" then
					month = w
				end
			end
			if week then
				local name = account.group or account.agent or harness
				if not go and account.plan and account.plan ~= "" then
					name = `{name} · {account.plan}`
				end
				table.insert(out, {
					key = `{harness}-{account.id}`,
					name = name,
					mark = account.mark,
					rolling = rolling,
					week = week,
					month = month,
					error = account.error,
				})
			end
		end
	end
	table.sort(out, function(a, b)
		return a.key < b.key
	end)
	return out
end)

local function ink(used: number): string
	return if used >= 0.95 then "$danger" elseif used >= 0.8 then "$warning" else "$accent"
end

local function card(row: State<Meter>): Node
	local function window(label: string, read: () -> Window?): Node
		return ui.show(function()
			return read() ~= nil
		end, ui.row {
			gap = "$space.2",
			items = "center",
			ui.text { locale.t(label), w = 52, text_size = "$font.size.xs", color = "$text.tertiary" },
			ui.text {
				function(): string
					local w = read()
					return if w then `{math.floor(w.used * 100 + 0.5)}%` else ""
				end,
				w = 40, tabular = true, text_size = "$font.size.sm", weight = "$font.weight.semibold",
				color = function()
					local w = read()
					return if w and w.used >= 0.8 then ink(w.used) else "$text.primary"
				end,
			},
			ui.text {
				function(): string
					local w = read()
					return if w then ProviderCard.reset_words(w.resets) or "" else ""
				end,
				text_size = "$font.size.xs", color = "$text.secondary",
			},
		})
	end
	return HoverCard.Card {
		id = "plan-usage-card",
		px = "$space.3", py = "$space.2", gap = "$space.1",
		ui.text { function() return row:get().name end, color = "$text.secondary", text_size = "$font.size.xs" },
		window("ds.provider_card.rolling", function() return row:get().rolling end),
		window("ds.provider_card.week", function() return row:get().week end),
		window("ds.provider_card.month", function() return row:get().month end),
		ui.show(function() return row:get().error ~= nil end, ui.text {
			function() return row:get().error or "" end, color = "$warning", text_size = "$font.size.xs",
		}),
	}
end

-- As in Quick Picks, the fill tracks the week and the dot tracks five hours.
local function meter(first: Meter, _i: number, row: State<Meter>): Node
	local width = 64
	return ui.row {
		id = `plan-usage-{first.key}`,
		items = "center", gap = "$space.2", px = "$space.2", h = 24, shrink = 0,
		pointer_events = "auto",
		tooltip = card(row),
		tooltip_placement = { side = "bottom", align = "start", offset = 6 },
		tooltip_delay = 0,
		AgentMark { label = first.name, mark = first.mark, size = 14, bare = true },
		ui.div {
			relative = true, w = width, h = 10, rounded = "$radius.full", bg = "$border.strong", overflow = "hidden",
			ui.div {
				absolute = true, left = 0, top = 0, bottom = 0,
				w = function() return width * row:get().week.used end,
				bg = function() return ink(row:get().week.used) end,
			},
			ui.show(function() return row:get().rolling ~= nil end, ui.div {
				absolute = true, top = 3, w = 4, h = 4, rounded = "$radius.full", bg = "#ffffff",
				left = function()
					local w = row:get().rolling
					return math.clamp(width * (if w then w.used else 0) - 2, 3, width - 7)
				end,
			}),
		},
	}
end

return function(): Node
	ui.effect(function()
		agents.watch_device("")
	end)
	return ui.row {
		items = "center", gap = "$space.2", pointer_events = "none",
		ui.each(meters, meter, { key = function(r: Meter) return r.key end }),
	}
end
