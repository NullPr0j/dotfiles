// somebar - dwl bar
// See LICENSE file for copyright and license details.

#pragma once
#include "common.hpp"

constexpr bool topbar = true;

constexpr int paddingX = 10;
constexpr int paddingY = 4;

// Gruvbox Dark Palette
#define GRV_BG        0x28, 0x28, 0x28 // #282828 (dark0)
#define GRV_BG_DARK   0x1d, 0x20, 0x21 // #1d2021 (dark0_hard)
#define GRV_BG_LIGHT  0x3c, 0x38, 0x36 // #3c3836 (dark1)
#define GRV_FG        0xeb, 0xdb, 0xb2 // #ebdbb2 (light1)
#define GRV_FG_DIM    0xa8, 0x99, 0x84 // #a89984 (gray_245)
#define GRV_ORANGE    0xfe, 0x80, 0x19 // #fe8019 (orange)
#define GRV_RED       0xcc, 0x24, 0x1d // #cc241d (red)
#define GRV_YELLOW    0xd7, 0x99, 0x21 // #d79921 (yellow)

constexpr const char* font = "Noto Sans, Symbols Nerd Font 10";

// Center clock strftime format (set to nullptr or "" to disable)
constexpr const char* clockFormat = "%a %d %b  %H:%M";

constexpr ColorScheme colorInactive = {
    /* tag_fg:      */ Color(GRV_FG_DIM),
    /* tag_bg:      */ Color(GRV_BG_DARK),
    /* titlebar_fg: */ Color(GRV_FG_DIM),
    /* titlebar_bg: */ Color(GRV_BG),
    /* layout_fg:   */ Color(GRV_FG_DIM),
    /* layout_bg:   */ Color(GRV_BG),
    /* status_fg:   */ Color(GRV_FG),
    /* status_bg:   */ Color(GRV_BG),
};
constexpr ColorScheme colorActive = {
    /* tag_fg:      */ Color(GRV_BG_DARK),
    /* tag_bg:      */ Color(GRV_ORANGE),
    /* titlebar_fg: */ Color(GRV_FG),
    /* titlebar_bg: */ Color(GRV_BG),
    /* layout_fg:   */ Color(GRV_ORANGE),
    /* layout_bg:   */ Color(GRV_BG),
    /* status_fg:   */ Color(GRV_FG),
    /* status_bg:   */ Color(GRV_BG),
};
constexpr const char* termcmd[] = {"dwl-terminal", nullptr};
constexpr const char* ctxmenucmd[] = {"dwl-context-menu", nullptr};

static std::vector<std::string> tagNames = {
	"", "󰈹", "",
	"4", "5", "6",
	"7", "8", "9", "10",
};

constexpr Button buttons[] = {
	{ ClkTagBar,       BTN_RIGHT,  spawn,      {.v = ctxmenucmd} },
	{ ClkLayoutSymbol, BTN_RIGHT,  spawn,      {.v = ctxmenucmd} },
	{ ClkWinTitle,     BTN_RIGHT,  spawn,      {.v = ctxmenucmd} },
	{ ClkStatusText,   BTN_RIGHT,  spawn,      {.v = ctxmenucmd} },
};
