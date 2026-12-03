-- Hyprland config, ported from the i3 config. Keybindings follow i3 (and
-- mostly match Omarchy); colours are Catppuccin Frappe like the i3 theme.
-- Reference: https://wiki.hypr.land/configuring/

local terminal = "kitty"
local launcher = "rofi -show combi -show-icons -theme nord -font 'Hack Nerd Font Mono 16'"
local sshMenu  = "rofi -show ssh -show-icons -theme nord -font 'Hack Nerd Font Mono 16'"
local wallpaper = os.getenv("HOME") .. "/Pictures/Wallpapers/background.png"
local mod = "SUPER"

-- Catppuccin Frappe
local blue    = "rgb(8caaee)"
local surface = "rgb(414559)"

---- MONITOR ----
-- 4K at the same effective size as the old Xft.dpi 156 under X11.
-- Super+/ cycles through the scales below (like Omarchy).
local scales = { "1", "1.25", "1.6", "2" }
local defaultScale = "1.6"

local function setScale(output, scale)
    hl.monitor({ output = output, mode = "preferred", position = "auto", scale = scale })
end

setScale("", defaultScale)

local function cycleScale()
    local m = hl.get_active_monitor()
    if not m then return end
    local next = scales[1]
    for i, s in ipairs(scales) do
        if math.abs(m.scale - tonumber(s)) < 0.01 then
            next = scales[i % #scales + 1]
            break
        end
    end
    setScale(m.name, next)
    hl.exec_cmd("notify-send -t 1500 'Display scale' '" .. next .. "x'")
end

-- XWayland apps render at 1x and Hyprland would upscale them (blurry);
-- this hands them native pixels instead.
hl.config({ xwayland = { force_zero_scaling = true } })

---- AUTOSTART ----
-- hypridle runs as a systemd user service (programs.hyprland), so it is
-- not started here.
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -m fill -i " .. wallpaper)
    hl.exec_cmd("dunst")
end)

---- ENVIRONMENT ----
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

---- LOOK AND FEEL ----
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 1,
        col = {
            active_border   = blue,
            inactive_border = surface,
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 4,
        shadow   = { enabled = false },
        blur     = { enabled = false },
    },
    animations = { enabled = false },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
})

---- INPUT ----
-- US + Greek, alt+space toggles between them (same as under X11).
hl.config({
    input = {
        kb_layout      = "us,gr",
        kb_options     = "grp:alt_space_toggle",
        follow_mouse   = 1,
        natural_scroll = true,
        touchpad = { natural_scroll = true },
    },
})

---- KEYBINDINGS ----
local function bind(keys, dispatcher, opts)
    hl.bind(keys, dispatcher, opts)
end

bind(mod .. " + RETURN",        hl.dsp.exec_cmd(terminal))
bind(mod .. " + D",             hl.dsp.exec_cmd(launcher))
bind(mod .. " + SPACE",         hl.dsp.exec_cmd(launcher))
bind(mod .. " + C",             hl.dsp.exec_cmd(sshMenu))
bind(mod .. " + SHIFT + V",     hl.dsp.exec_cmd("pavucontrol"))

bind(mod .. " + SHIFT + Q",     hl.dsp.window.close())
bind(mod .. " + W",             hl.dsp.window.close())
bind(mod .. " + F",             hl.dsp.window.fullscreen())
bind(mod .. " + SHIFT + SPACE", hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + E",             hl.dsp.layout("togglesplit"))

-- Focus and move: i3 uses j/k/l/; for left/down/up/right, plus arrows.
local directions = {
    { "J", "left" }, { "K", "down" }, { "L", "up" }, { "semicolon", "right" },
    { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
}
for _, d in ipairs(directions) do
    bind(mod .. " + " .. d[1],             hl.dsp.focus({ direction = d[2] }))
    bind(mod .. " + SHIFT + " .. d[1],     hl.dsp.window.move({ direction = d[2] }))
end

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
bind("CTRL + ALT + left",  hl.dsp.focus({ workspace = "e-1" }))
bind("CTRL + ALT + right", hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize with the mouse
bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Session
bind(mod .. " + SHIFT + C", hl.dsp.reload_config())
bind(mod .. " + SHIFT + E", hl.dsp.exit())
bind(mod .. " + ESCAPE",    hl.dsp.exec_cmd("hyprlock"))
bind(mod .. " + slash",     cycleScale)
bind(mod .. " + ALT + SPACE", hl.dsp.exec_cmd("sysmenu"))

-- Screenshot: select an area, annotate/save in swappy
bind("Print", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | swappy -f -"))

-- Media keys (F8-F12 as in i3, plus the XF86 keys)
local volUp   = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
local volDown = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
local mute    = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
bind("F12", hl.dsp.exec_cmd(volUp),   { locked = true, repeating = true })
bind("F11", hl.dsp.exec_cmd(volDown), { locked = true, repeating = true })
bind("F10", hl.dsp.exec_cmd(mute),    { locked = true })
bind("F9",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
bind("F8",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(volUp),   { locked = true, repeating = true })
bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(volDown), { locked = true, repeating = true })
bind("XF86AudioMute",        hl.dsp.exec_cmd(mute),    { locked = true })
bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

---- WINDOW RULES ----
hl.window_rule({
    name  = "float-media",
    match = { class = "^(vlc|mpv|Totem|MPlayer)$" },
    float = true,
})
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})
