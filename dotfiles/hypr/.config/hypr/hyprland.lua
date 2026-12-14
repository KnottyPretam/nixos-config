-- Hyprland config. Lua since Hyprland 0.57, which dropped hyprlang
-- (hyprland.conf) entirely: 0.57 reads only ~/.config/hypr/hyprland.lua, and
-- when that is missing it silently writes a stock template - default binds,
-- none of ours. Home Manager writes this file there (home.nix).
--
-- API reference: <hyprland pkg>/share/hypr/stubs/hl.meta.lua and
-- https://wiki.hypr.land/configuring/. Check before switching with
--   Hyprland --verify-config -c <this file>
-- (always pass -c: without it, verify-config regenerates the stock template).
-- It catches syntax errors, unknown config keys, rule fields and bad matcher
-- values, but NOT unknown keys inside a dispatcher's table - those are
-- silently ignored, e.g. hl.dsp.window.move({ silent = true }) is not silent.


--------------
-- MONITORS --
--------------

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })


-----------------
-- MY PROGRAMS --
-----------------

local terminal    = "ghostty"
local fileManager = "ghostty -e yazi"


---------------
-- AUTOSTART --
---------------

-- waybar, mako, hypridle and hyprlock are managed as systemd user units by
-- home-manager (see home.nix); they bind to graphical-session.target, which
-- uwsm sets up.



---------------------------
-- ENVIRONMENT VARIABLES --
---------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")



-------------------
-- LOOK AND FEEL --
-------------------

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 20,

        border_size = 2,

        col = {
            -- A gradient must be a table: a multi-colour string is rejected.
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        -- `pseudotile` was removed in 0.56 - pseudotiling is runtime-only now,
        -- via the pseudo dispatcher (bound to SUPER+P below).
        preserve_split = true, -- You probably want this
    },

    master = {
        new_status = "master",
    },

    misc = {
        -- hyprpaper covers this anyway, but leaving it on means Hyprland renders a
        -- background nobody sees - and it is what you fall back to if hyprpaper fails.
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },

    -- Put away the rhythm / AI overlay whenever the workspace actually changes.
    -- This is what covers the 3-finger swipe below; the SUPER+[0-9] binds go
    -- through ws-go instead, because switching to the workspace you are ALREADY on
    -- is a no-op and so never reaches this.
    binds = {
        hide_special_on_workspace_change = true,
    },
})

-- Curves: hl.curve(name, { type = "bezier", points = { {X0, Y0}, {X1, Y1} } })
hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear",         { type = "bezier", points = { { 0, 0 },       { 1, 1 } } })
hl.curve("almostLinear",   { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 } } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 } } })

-- Animations; a curve must be defined above before it is used here.
hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })


-----------
-- INPUT --
-----------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })



-----------------
-- KEYBINDINGS --
-----------------

-- Every bind carries a description: help-sheet (SUPER+SHIFT+H) lists binds
-- from `hyprctl binds -j` by it. Flags map from the old bind variants as:
--   bindd  -> { description = ... }        bindn -> non_consuming = true
--   binde  -> repeating = true             bindl -> locked = true
--   bindm  -> mouse = true (missing from the stub's BindOptions; the source reads it)
local mainMod = "SUPER" -- Sets "Windows" key as main modifier

local function bind(keys, desc, dispatcher, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, dispatcher, opts)
end

local function sup(key) return mainMod .. " + " .. key end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

bind(sup("T"), "Terminal", exec(terminal))
bind(sup("W"), "Browser", exec("google-chrome-stable"))
bind(sup("B"), "Grok Bot", exec("grokbot-toggle"))
bind(sup("bracketleft"), "Previous tab in group", hl.dsp.group.prev())
bind(sup("bracketright"), "Next tab in group", hl.dsp.group.next())
bind(sup("X"), "Close window", hl.dsp.window.close())
bind(sup("Z"), "Fullscreen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind(sup("Q"), "Exit Hyprland", hl.dsp.exit())
bind(sup("Escape"), "Lock screen", exec("loginctl lock-session"))
bind(sup("E"), "File manager", exec(fileManager))
bind(sup("V"), "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
bind(sup("F"), "App launcher (rofi)", exec("rofi -show drun -show-icons"))
bind(sup("G"), "AI scratchpad", exec("ai-scratchpad-toggle"))
bind(sup("SHIFT + H"), "Keyboard shortcuts", exec("help-sheet"))
-- ALT+Tab, while any overlay (special workspace) is up, first steps through
-- that overlay's windows - so a popup or dialog that landed behind it can be
-- reached, focused and raised - then cycles the AI overlays; other overlays wrap
-- to their first window. Fires once per press, so holding ALT and tapping Tab cycles - NOT
-- `repeating`, which is keyboard autorepeat and would spin through the apps.
-- The script no-ops when no overlay is up, or when the overlay is a single
-- window with no rotation (rhythm).
-- non_consuming: the focused app still receives ALT+Tab, which the rhythm
-- note app below cycles its views with - a plain bind would grab the chord
-- everywhere and starve it.
bind("ALT + Tab", "Overlay: its windows and popups then the next overlay",
    exec("ai-scratchpad-next"), { non_consuming = true })

-- rhythm note app. Its in-app view cycling is ALT+Tab, mapped inside
-- lua/rhythm.lua; the overlay cycler above passes the chord through, and
-- no-ops while rhythm (not an overlay) is up.
bind(sup("N"), "Rhythm notes", exec("rhythm-toggle"))
-- No-ops unless the rhythm window is focused.
bind(sup("C"), "Rhythm new note", exec("rhythm-new"))
-- The tmux radar: an Electron window drawing the tmux tree and the agents in it
-- (tmux-radar, its own checkout in ~/tools). Up, away, up again.
bind(sup("R"), "tmux radar", exec("tmux-radar-toggle"))
-- One line into the activity radar, without opening anything. The radar's
-- whole value is that offline work -- a conversation, a trip to the lab -- ends
-- up in the same history as terminal work.
bind(sup("I"), "Rhythm capture activity", exec("rhythm-capture"))
bind(sup("P"), "Pseudotile", hl.dsp.window.pseudo()) -- dwindle
bind(sup("space"), "Toggle split direction", hl.dsp.layout("togglesplit")) -- dwindle

-- Move focus with mainMod + H/J/K/L
bind(sup("H"), "Focus left", hl.dsp.focus({ direction = "left" }))
bind(sup("L"), "Focus right", hl.dsp.focus({ direction = "right" }))
bind(sup("K"), "Focus up", hl.dsp.focus({ direction = "up" }))
bind(sup("J"), "Focus down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]; move the active window to one with
-- mainMod + SHIFT + [0-9]. Switching goes through ws-go so an open overlay is
-- put away too (see binds.hide_special_on_workspace_change above).
for i = 1, 10 do
    local key = tostring(i % 10) -- 10 maps to key 0
    bind(sup(key), "Workspace " .. i, exec("ws-go " .. i))
    bind(sup("SHIFT + " .. key), "Move window to workspace " .. i, hl.dsp.window.move({ workspace = i }))
end
-- Cycle the occupied workspaces on this monitor, wrapping; `m±1` never lands on
-- a special workspace. Through ws-go like the number keys, so an open overlay
-- is dismissed too.
bind(sup("Tab"), "Next workspace", exec("ws-go m+1"))
bind(sup("SHIFT + Tab"), "Previous workspace", exec("ws-go m-1"))

-- Example special workspace (scratchpad)
bind(sup("S"), "Scratchpad", hl.dsp.workspace.toggle_special("magic"))
bind(sup("SHIFT + S"), "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
bind(sup("mouse_down"), "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
bind(sup("mouse_up"), "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind(sup("mouse:272"), "Move window (drag)", hl.dsp.window.drag(), { mouse = true })
bind(sup("mouse:273"), "Resize window (drag)", hl.dsp.window.resize(), { mouse = true })

-- MISC {SCREENSHOTS, ETC}
bind("Print", "Screenshot active window", exec("hyprshot -m window -m active -o ~/Pictures/Screenshots"))
bind("SHIFT + Print", "Screenshot region", exec("hyprshot -m region -o ~/Pictures/Screenshots"))
bind("CTRL + Print", "Screenshot whole screen", exec("hyprshot -m output -o ~/Pictures/Screenshots"))
bind(sup("Print"), "Screenshot active window", exec("hyprshot -m window -m active -o ~/Pictures/Screenshots"))
bind(sup("SHIFT + Print"), "Screenshot region", exec("hyprshot -m region -o ~/Pictures/Screenshots"))
bind(sup("CTRL + Print"), "Screenshot pick a window", exec("hyprshot -m window -o ~/Pictures/Screenshots"))

-- Laptop multimedia keys for volume and LCD brightness: repeat while held,
-- and work on the lock screen.
local held = function() return { repeating = true, locked = true } end
bind("XF86AudioRaiseVolume", "Volume up", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held())
bind("XF86AudioLowerVolume", "Volume down", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held())
bind("XF86AudioMute", "Mute audio", exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), held())
bind("XF86AudioMicMute", "Mute microphone", exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), held())
bind("XF86MonBrightnessUp", "Brightness up", exec("brightnessctl -e4 -n2 set 5%+"), held())
bind("XF86MonBrightnessDown", "Brightness down", exec("brightnessctl -e4 -n2 set 5%-"), held())

-- Requires playerctl. Work on the lock screen.
bind("XF86AudioNext", "Next track", exec("playerctl next"), { locked = true })
bind("XF86AudioPause", "Play/pause", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPlay", "Play/pause", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPrev", "Previous track", exec("playerctl previous"), { locked = true })


----------------------------
-- WINDOWS AND WORKSPACES --
----------------------------

-- hl.window_rule({ match = { <prop> = <regex|bool> }, <effect> = <value>, ... })
-- Boolean effects and matchers take Lua booleans - the old "on"/"off" strings
-- are rejected. One rule may carry several effects. Rules are left unnamed on
-- purpose: two rules given the same `name` MERGE into one.

-- Ignore maximize requests from apps. You'll probably like this.
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Fix some dragging issues with XWayland
hl.window_rule({
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- --- Pop-up viewers: float + center ---
hl.window_rule({ match = { class = "^(imv)$" }, float = true, center = true, size = "monitor_w*0.6 monitor_h*0.75" })
hl.window_rule({ match = { class = "^(Zathura)$" }, float = true, center = true, size = "monitor_w*0.65 monitor_h*0.85" })

-- --- AI scratchpad (SUPER+G) popups: float + center ---
-- A login popup (Google sign-in, "Sign in - Claude") shares the web-app's
-- class and opens on its special workspace TILED - underneath the floating
-- app window, where it cannot be reached. Floated, it maps on top with focus.
-- No size: popups keep their own; the app window gets its size from the exec
-- rule in ai-scratchpad-show.
hl.window_rule({ match = { class = "^chrome-(chatgpt\\.com|claude\\.ai|grok\\.com)__-Default$" }, float = true, center = true })

-- --- Any overlay: new windows float on top, not tiled underneath ---
-- The same trap for every overlay, present and future: a window that maps onto
-- a special workspace already holding a floating window (a dialog, a popup, a
-- terminal opened while the overlay has focus) would tile beneath it. Keyed on
-- the workspace, not on classes: s[true] = special, w[f1-99] = it already has
-- a floating window. All-tiled special workspaces (tabbed groups) do not match. ALT+Tab reaches whatever slips through anyway.
hl.window_rule({ match = { workspace = "s[true] w[f1-99]" }, float = true, center = true })

-- --- Grok Bot (SUPER+B, grokbot-toggle): a popup on its own special workspace ---
-- Rules on the class, not an exec rule: Electron hands a second launch (and the
-- grokbot:// sign-in callback) to the running instance. Every Grok Bot window
-- floats there; only the main one, titled "Grok Bot", gets the overlay size -
-- dialogs keep their own.
hl.window_rule({ match = { class = "^grok-bot$" }, workspace = "special:grokbot", float = true, center = true })
hl.window_rule({ match = { class = "^grok-bot$", title = "^Grok Bot$" }, size = "monitor_w*0.6 monitor_h*0.75" })

-- --- tmux radar (SUPER+R, tmux-radar-toggle): the tmux / agent graph ---
-- Electron, so rules on the class like Grok Bot. Bigger than the other popups:
-- it draws every tmux session, window and pane, and scrolls past a screenful.
hl.window_rule({
    match = { class = "^tmux-radar$" },
    workspace = "special:radar", float = true, center = true, size = "monitor_w*0.95 monitor_h*0.9",
})
