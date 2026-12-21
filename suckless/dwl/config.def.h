/* Taken from https://github.com/djpohly/dwl/issues/466 */
#define COLOR(hex)    { ((hex >> 24) & 0xFF) / 255.0f, \
                        ((hex >> 16) & 0xFF) / 255.0f, \
                        ((hex >> 8) & 0xFF) / 255.0f, \
                        (hex & 0xFF) / 255.0f }
/* appearance */
static const int sloppyfocus               = 1;  /* focus follows mouse */
static const int bypass_surface_visibility = 0;  /* 1 means idle inhibitors will disable idle tracking even if it's surface isn't visible  */
static const unsigned int borderpx         = 1;  /* border pixel of windows */
static const unsigned int snap             = 32; /* snap pixel */
static const float rootcolor[]             = COLOR(0x282828ff); /* Gruvbox dark0 */
static const float bordercolor[]           = COLOR(0x504945ff); /* Gruvbox dark2 */
static const float focuscolor[]            = COLOR(0xfe8019ff); /* Gruvbox orange (matches Hyprland active border) */
static const float urgentcolor[]           = COLOR(0xcc241dff); /* Gruvbox red */
static const float fullscreen_bg[]         = {0.1f, 0.1f, 0.1f, 1.0f};

/* tagging - TAGCOUNT must be no greater than 31 */
#define NUM_NORMAL_TAGS (10)
#define TAG_MINIMIZE    (1u << 10)
#define TAG_ANDROID     (1u << 11)
#define TAG_SECRET      (1u << 12)
#define TAG_WHATSAPP    (1u << 13)
#define TAGCOUNT        (14)
#define NORMALTAGMASK   ((1u << NUM_NORMAL_TAGS) - 1)

/* logging */
static int log_level = WLR_ERROR;

static const Rule rules[] = {
	/* app_id                          title               tags mask     isfloating   monitor */
	{ "floating",                      NULL,               0,            1,           -1 },
	{ "bluetooth",                     NULL,               0,            1,           -1 },
	{ "blueman-manager",               NULL,               0,            1,           -1 },
	{ "pavucontrol",                   NULL,               0,            1,           -1 },
	{ "org.pulseaudio.pavucontrol",    NULL,               0,            1,           -1 },
	{ "qalculate-gtk",                 NULL,               0,            1,           -1 },
	{ "qimgv",                         NULL,               0,            1,           -1 },
	{ "nwg-look",                      NULL,               0,            1,           -1 },
	{ "gnome-disks",                   NULL,               0,            1,           -1 },
	{ "nm-connection-editor",          NULL,               0,            1,           -1 },
	{ "zen",                           NULL,               1 << 1,       1,           -1 }, /* tag 2, float */
	{ "zen",                           "Picture-in-Picture", TAG_ANDROID, 1,          -1 }, /* special:android */
	{ "brave-origin",                  NULL,               1 << 1,       0,           -1 }, /* tag 2 */
	{ "brave-browser",                 NULL,               1 << 2,       0,           -1 }, /* tag 3 */
	{ "Brave-browser",                 NULL,               1 << 2,       0,           -1 }, /* tag 3 */
	{ "discord",                       NULL,               1 << 4,       0,           -1 }, /* tag 5 */
	{ "org.prismlauncher.PrismLauncher", NULL,             1 << 9,       1,           -1 }, /* tag 10, float */
	{ "hytale-f2p-launcher",           NULL,               1 << 9,       1,           -1 }, /* tag 10, float */
	{ "mpv",                           NULL,               1 << 0,       0,           -1 }, /* tag 1 */
	{ "Eclipse",                       NULL,               0,            1,           -1 },
	{ "waydroid.com.whatsapp",         NULL,               TAG_WHATSAPP, 0,           -1 },
};

/* layout(s) */
static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[]=",      tile },
	{ "><>",      NULL },    /* no layout function means floating behavior */
	{ "[M]",      monocle },
};

/* monitors */
static const MonitorRule monrules[] = {
	/* name        mfact  nmaster scale layout       rotate/reflect                x    y */
	{ "eDP-1",     0.55f, 1,      1,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   0,   0 },
	{ "HDMI-A-1",  0.55f, 1,      1,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   1920, 0 },
	{ NULL,        0.55f, 1,      1,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   -1,  -1 },
};

/* keyboard */
static const struct xkb_rule_names xkb_rules = {
	.rules = NULL,
	.model = NULL,
	.layout = "us,np",
	.variant = NULL,
	.options = "grp:alt_shift_toggle",
};

static const int repeat_rate = 25;
static const int repeat_delay = 600;

/* Trackpad */
static const int tap_to_click = 1;
static const int tap_and_drag = 1;
static const int drag_lock = 1;
static const int natural_scrolling = 1;
static const int mouse_natural_scrolling = 0;
static const int disable_while_typing = 1;
static const int left_handed = 0;
static const int middle_button_emulation = 0;
static const enum libinput_config_scroll_method scroll_method = LIBINPUT_CONFIG_SCROLL_2FG;
static const enum libinput_config_click_method click_method = LIBINPUT_CONFIG_CLICK_METHOD_BUTTON_AREAS;
static const uint32_t send_events_mode = LIBINPUT_CONFIG_SEND_EVENTS_ENABLED;
static const enum libinput_config_accel_profile accel_profile = LIBINPUT_CONFIG_ACCEL_PROFILE_ADAPTIVE;
static const double accel_speed = 0.3;
static const enum libinput_config_tap_button_map button_map = LIBINPUT_CONFIG_TAP_MAP_LRM;

#define MODKEY WLR_MODIFIER_LOGO

#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                    KEY,            view,            {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_CTRL,  KEY,            tagfollow,       {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_SHIFT, KEY,            tag,             {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_ALT,   KEY,            toggleview,      {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT,KEY,toggletag,  {.ui = 1 << TAG} }

#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

/* commands */
static const char *termcmd[]       = { "dwl-terminal", NULL };
static const char *termalt[]       = { "kitty", "-1", "--class=Terminal", NULL };
static const char *menucmd[]       = { "dwl-menu", NULL };
static const char *nmtcmd[]        = { "foot", "--app-id=floating", "-T", "Network Manager", "-e", "nmtui", NULL };

static const Key keys[] = {
	/* modifier                  key                            function          argument */
	/* Applications & Terminals */
	{ MODKEY,                    XKB_KEY_Return,                spawn,            {.v = termcmd} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Return,                spawn,            {.v = termalt} },
	{ MODKEY,                    XKB_KEY_d,                     spawn,            {.v = menucmd} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_b,                     spawn,            SHCMD("pkill -x bluetuith || foot --app-id=bluetooth -T 'Bluetooth Manager' -e bluetuith") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_n,                     spawn,            {.v = nmtcmd} },

	/* Window Management */
	{ MODKEY,                    XKB_KEY_q,                     killclient,       {0} },
	{ MODKEY,                    XKB_KEY_j,                     focusstack,       {.i = +1} },
	{ MODKEY,                    XKB_KEY_k,                     focusstack,       {.i = -1} },
	{ MODKEY,                    XKB_KEY_h,                     setmfact,         {.f = -0.05f} },
	{ MODKEY,                    XKB_KEY_l,                     setmfact,         {.f = +0.05f} },
	{ MODKEY,                    XKB_KEY_i,                     incnmaster,       {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_d,                     incnmaster,       {.i = -1} },
	{ MODKEY,                    XKB_KEY_t,                     setlayout,        {.v = &layouts[0]} },
	{ MODKEY,                    XKB_KEY_f,                     setlayout,        {.v = &layouts[1]} },
	{ MODKEY,                    XKB_KEY_m,                     setlayout,        {.v = &layouts[2]} },
	{ MODKEY,                    XKB_KEY_space,                 setlayout,        {0} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_space,                 togglefloating,   {0} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_f,                     togglefullscreen, {0} },
	{ 0,                         XKB_KEY_F11,                   togglefullscreen, {0} },

	/* Emojis, Clipboard & Utilities */
	{ MODKEY,                    XKB_KEY_e,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/emoji.sh") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_e,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/emoji.sh") },
	{ MODKEY,                    XKB_KEY_v,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/clipmenu.sh") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_v,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/clipdel.sh") },
	{ MODKEY,                    XKB_KEY_w,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/wallpaper_switcher") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_x,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/powermenu") },
	{ WLR_MODIFIER_ALT,          XKB_KEY_x,                     spawn,            SHCMD("swaync-client -t -sw") },
	{ MODKEY|WLR_MODIFIER_ALT,   XKB_KEY_space,                 spawn,            SHCMD("/home/nullproj/.local/bin/ibus-nepali-toggle") },

	/* Screenshots */
	{ 0,                         XKB_KEY_Print,                 spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/screenshot.sh -f") },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_Print,                 spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/screenshot.sh -a") },
	{ MODKEY,                    XKB_KEY_Print,                 spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/screenshot.sh -m") },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_p,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/open_latest.sh") },

	/* Brightness Control */
	{ 0,                         XKB_KEY_XF86MonBrightnessUp,   spawn,            SHCMD("brightnessctl set +5%") },
	{ WLR_MODIFIER_ALT,          XKB_KEY_XF86MonBrightnessUp,   spawn,            SHCMD("brightnessctl set +1%") },
	{ 0,                         XKB_KEY_XF86MonBrightnessDown, spawn,            SHCMD("brightnessctl set 5%-") },
	{ WLR_MODIFIER_ALT,          XKB_KEY_XF86MonBrightnessDown, spawn,            SHCMD("brightnessctl set 1%-") },
	{ 0,                         XKB_KEY_XF86Search,            spawn,            SHCMD("brightnessctl set +5%") },
	{ 0,                         XKB_KEY_XF86Reload,            spawn,            SHCMD("brightnessctl set 5%-") },

	/* Audio / Volume Control */
	{ 0,                         XKB_KEY_XF86AudioRaiseVolume,  spawn,            SHCMD("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+") },
	{ WLR_MODIFIER_ALT,          XKB_KEY_XF86AudioRaiseVolume,  spawn,            SHCMD("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 1%+") },
	{ 0,                         XKB_KEY_XF86AudioLowerVolume,  spawn,            SHCMD("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%-") },
	{ WLR_MODIFIER_ALT,          XKB_KEY_XF86AudioLowerVolume,  spawn,            SHCMD("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 1%-") },
	{ 0,                         XKB_KEY_XF86AudioMute,         spawn,            SHCMD("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") },
	{ 0,                         XKB_KEY_XF86AudioMicMute,      spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/toggle_mic.sh") },
	{ WLR_MODIFIER_ALT,          XKB_KEY_m,                     spawn,            SHCMD("/home/nullproj/.config/dwl/scripts/toggle_mic.sh") },

	/* Tag and Workspace Navigation */
	{ MODKEY,                    XKB_KEY_Tab,                   view,             {0} },
	{ MODKEY,                    XKB_KEY_comma,                 shiftview,        {.i = -1} },
	{ MODKEY,                    XKB_KEY_period,                shiftview,        {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_comma,                 shifttag,         {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_period,                shifttag,         {.i = +1} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_comma,                 shifttagfollow,   {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_period,                shifttagfollow,   {.i = +1} },

	/* Monitor Navigation */
	{ MODKEY,                    XKB_KEY_bracketleft,           focusmon,         {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY,                    XKB_KEY_bracketright,          focusmon,         {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_bracketleft,           tagmon,           {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_bracketright,          tagmon,           {.i = WLR_DIRECTION_RIGHT} },

	TAGKEYS(                     XKB_KEY_1,                     0),
	TAGKEYS(                     XKB_KEY_2,                     1),
	TAGKEYS(                     XKB_KEY_3,                     2),
	TAGKEYS(                     XKB_KEY_4,                     3),
	TAGKEYS(                     XKB_KEY_5,                     4),
	TAGKEYS(                     XKB_KEY_6,                     5),
	TAGKEYS(                     XKB_KEY_7,                     6),
	TAGKEYS(                     XKB_KEY_8,                     7),
	TAGKEYS(                     XKB_KEY_9,                     8),
	TAGKEYS(                     XKB_KEY_0,                     9),

	/* Scratchpad / Special Workspaces (excluded from cycles) */
	{ MODKEY,                    XKB_KEY_minus,                 togglespecial,    {.ui = TAG_MINIMIZE} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_minus,                 tag,              {.ui = TAG_MINIMIZE} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_minus,                 tagfollow,        {.ui = TAG_MINIMIZE} },
	/* Meta Tilde (all normal workspaces 1-10; excludes -, a, r, s) */
	{ MODKEY,                    XKB_KEY_grave,                 viewall,          {0} },
	{ MODKEY,                    XKB_KEY_asciitilde,            viewall,          {0} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_grave,                 tag,              {.ui = NORMALTAGMASK} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_asciitilde,            tag,              {.ui = NORMALTAGMASK} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_grave,                 tagfollow,        {.ui = NORMALTAGMASK} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_asciitilde,            tagfollow,        {.ui = NORMALTAGMASK} },
	{ MODKEY,                    XKB_KEY_a,                     togglespecial,    {.ui = TAG_ANDROID} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_a,                     tag,              {.ui = TAG_ANDROID} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_a,                     tagfollow,        {.ui = TAG_ANDROID} },
	{ MODKEY,                    XKB_KEY_r,                     togglespecial,    {.ui = TAG_SECRET} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_r,                     tag,              {.ui = TAG_SECRET} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_r,                     tagfollow,        {.ui = TAG_SECRET} },
	{ MODKEY,                    XKB_KEY_s,                     togglespecial,    {.ui = TAG_WHATSAPP} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_s,                     tag,              {.ui = TAG_WHATSAPP} },
	{ MODKEY|WLR_MODIFIER_CTRL,  XKB_KEY_s,                     tagfollow,        {.ui = TAG_WHATSAPP} },

	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_q,                     quit,             {0} },
	{ WLR_MODIFIER_CTRL|WLR_MODIFIER_ALT, XKB_KEY_BackSpace,    quit,             {0} },

#define CHVT(n) { WLR_MODIFIER_CTRL|WLR_MODIFIER_ALT,XKB_KEY_F##n, chvt, {.ui = (n)} }
	CHVT(1), CHVT(2), CHVT(3), CHVT(4), CHVT(5), CHVT(6),
	CHVT(7), CHVT(8), CHVT(9), CHVT(10), CHVT(11), CHVT(12),
};

static const Button buttons[] = {
	{ MODKEY, BTN_LEFT,   moveresize,     {.ui = CurMove} },
	{ MODKEY, BTN_MIDDLE, togglefloating, {0} },
	{ MODKEY, BTN_RIGHT,  moveresize,     {.ui = CurResize} },
	{ 0,      BTN_RIGHT,  spawn,          {.v = menucmd} },
};

static const Axis axes[] = {
	{ 0, 0, NULL, {0} },
};

