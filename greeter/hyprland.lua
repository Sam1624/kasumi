-- Hyprland config used only by the login screen. Replaced on every
-- `scripts/greeter.sh install`: put keyboard layouts and monitors into
-- /etc/kasumi-greeter/local.lua instead.

-- Without a single bind, any config error makes Hyprland enable emergency
-- binds, and SUPER+Q would open a terminal on the login screen. Keep this first.
hl.bind("CTRL + ALT + SHIFT + SUPER + F24", function() end)

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.config({
	input = { kb_layout = "us", follow_mouse = 0 },
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		disable_autoreload = true,
		background_color = "rgb(000000)",
	},
	animations = { enabled = false },
	xwayland = { enabled = false },
	ecosystem = { no_update_news = true, no_donation_nag = true },
	cursor = { inactive_timeout = 5 },
})

-- The greetd log category stays off: at debug level Quickshell writes down the
-- whole conversation with greetd, which does not belong in the journal.
hl.on("hyprland.start", function()
	hl.exec_cmd(
		[[systemd-cat -t kasumi-greeter qs --no-color --log-rules 'quickshell.service.greetd.debug=false' -p "$KASUMI_GREETER_SHARE/greeter.qml"; hyprctl dispatch 'hl.dsp.exit()']]
	)
end)

local ok, err = pcall(dofile, "/etc/kasumi-greeter/local.lua")
if not ok then
	print("kasumi-greeter: local.lua: " .. tostring(err))
end
