test("OpenCode Go title bar shows a usage-only account with three limits and updates on refresh", function()
	local app = mount("shell_fixture.luau")
	app:resize(1280, 800)
	app:frames(15)
	local function reading(weekly: number)
		local now = os.time()
		app:set_state("agents.on_device", { [""] = { opencode = { {
			id = "go", provider = "opencode-go-usage", group = "OpenCode Go", active = false, mark = "opencode",
			windows = {
				{ label = "5h", used = 0, resets = now + 1000 },
				{ label = "Week", used = weekly, resets = now + 86400 },
				{ label = "Month", used = 0.23, resets = now + 10 * 86400 },
			},
		} } } })
		app:frames(15)
	end
	reading(0.07)
	expect(app:has("#plan-usage-opencode-go")).to_be(true)
	app:hover("#plan-usage-opencode-go")
	app:frames(30)
	expect(app:has('#plan-usage-card >> "OpenCode Go"')).to_be(true)
	expect(app:has('#plan-usage-card >> "0%"')).to_be(true)
	expect(app:has('#plan-usage-card >> "7%"')).to_be(true)
	expect(app:has('#plan-usage-card >> "23%"')).to_be(true)
	expect(app:tree("#plan-usage-card"):find("resets", 1, true) ~= nil).to_be(true)
	reading(1)
	expect(app:has('#plan-usage-card >> "100%"')).to_be(true)
	app:set_state("agents.on_device", {})
	app:frames(15)
	expect(app:has("#plan-usage-opencode-go")).to_be(false)
	expect(app:error()).to_be(nil)
end)

test("OpenCode Go title bar readings also appear in Providers for a key", function()
	local app = mount("shell_fixture.luau")
	app:resize(1280, 900)
	app:frames(30)
	app:command("settings_stub.sign_in")
	app:command("shell.settings")
	app:frames(20)
	app:click('#settings-nav >> role:tab "Providers"')
	app:frames(30)
	local go = {
		id = "go", key = true, switchable = false, active = false, email = "Personal",
		provider = "opencode-go-usage", plan = "Go", session = 0.02, week = 0.07, month = 0.23,
	}
	local agent = {
		id = "opencode", name = "OpenCode", mark = "opencode", enabled = true, installed = true,
		accounts = { go }, groups = { { id = go.provider, name = "OpenCode Go", accounts = { go }, key = "OpenCode Go" } },
	}
	app:set_state("agents", { state = "ready", list = { agent } })
	app:frames(20)
	for _, text in { "Personal", "5-hour", "2%", "Week", "7%", "Month", "23%" } do
		expect(app:has(`#settings-page >> "{text}"`)).to_be(true)
	end
	expect(app:error()).to_be(nil)
end)
