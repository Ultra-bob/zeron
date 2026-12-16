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
