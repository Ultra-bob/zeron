require("@app/files_stub")
local shell = require("@app/shell_fixture")
local lanes = require("@app/screens/chat/lanes")
local shared = require("@app/screens/chat/shared")
local sessions = require("@account/sessions")

ui.command { id = "open_side_lane", title = "Open the side chat lane", run = function()
	lanes.open("a1", { kind = "side_chat", id = "s1", title = "Look into the flake" })
end }
ui.command { id = "open_subagent_lane", title = "Open a subagent child chat lane", run = function()
	local now = table.clone(sessions.now:peek() :: any)
	local children = table.clone(now.children or {})
	local a1 = table.clone(children.a1 or {})
	local found = false
	for _, c in a1 do
		if c.id == "k1" then
			found = true
		end
	end
	if not found then
		table.insert(a1, {
			id = "k1",
			parent = "a1",
			title = "Audit the parser",
			device = "mac",
			updated = os.time(),
			created = os.time(),
			child_kind = "subagent",
		})
	end
	children.a1 = a1
	now.children = children
	sessions.now:set(now)
	lanes.open_task("a1", "chat:k1")
end }
ui.command { id = "attach_side", title = "Attach a file to the side chat", run = function()
	shared.attach_files({ { name = "notes.txt", path = "/tmp/notes.txt", size = 4 } }, "s1")
end }
ui.command { id = "attach_subagent", title = "Attach a file to the subagent chat", run = function()
	shared.attach_files({ { name = "notes.txt", path = "/tmp/notes.txt", size = 4 } }, "k1")
end }
ui.command { id = "read_comments", title = "Read the plugin comments", run = function()
	local out = {}
	for key, c in shared.plugin_comments().review or {} do
		table.insert(out, `{key}@{c.session}`)
	end
	table.sort(out)
	ui.state("fixture_plugin_comments", ""):set(table.concat(out, ","))
end }

return shell
