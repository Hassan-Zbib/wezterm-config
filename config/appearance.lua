local wezterm = require('wezterm')
local gpu_adapters = require('utils.gpu-adapter')
local backdrops = require('utils.backdrops')
local colors = require('colors.custom')
local p = require('colors.palette')

-- See `front_end` in the table below for why this is OpenGL.
local front_end = 'OpenGL' ---@type 'WebGpu' | 'OpenGL' | 'Software'

-- Only WebGpu reads `webgpu_preferred_adapter`, and enumerating adapters costs
-- ~480ms on every config load, so OpenGL skips it entirely.
local vulkan_dgpu = front_end == 'WebGpu' and gpu_adapters:pick_manual('Vulkan', 'DiscreteGpu') or nil

-- Start in focus mode (no backdrop image); pass `false` to start on a backdrop.
-- Built before the table so `win32_system_backdrop` below reads the focus state
-- this call sets -- glass is on by default, so focus mode starts as Acrylic.
local initial_background = backdrops:initial_options(true)

return {
   -- Quarter-rate on a 240Hz panel. Was 120; dropped while chasing the text
   -- drift that turned out to be `unicode_version` (see config/general.lua), and
   -- kept here by choice -- the renderer was never at fault. The earlier note
   -- claimed 60 was a visible downgrade when scrolling; that was never measured,
   -- so put 120 back if it turns out to be true.
   -- Only costs anything while the screen is actually changing.
   max_fps = 60,
   -- OpenGL, for the focus-mode glass (utils/backdrops.lua). With NVIDIA's
   -- "Vulkan/OpenGL present method" on its default, Auto, it is the only
   -- renderer here that hands DWM a translucent window:
   --   * WebGpu on Dx12 cannot do per-pixel alpha at all (wezterm#6359).
   --   * WebGpu on Vulkan or wgpu's Gl stays opaque on Auto. Setting
   --     wezterm-gui.exe's NVIDIA profile to "Prefer native" makes it
   --     translucent, but it also made the tab bar flash and broke
   --     double-click-to-maximize. Keep that profile on Auto.
   -- The cost is blending (wezterm#3625: WebGpu composites in sRGB, OpenGL in
   -- native values): text renders thinner, hence SemiBold in config/fonts.lua,
   -- and the backdrop pipeline reads darker (retuned for OpenGL in
   -- utils/backdrops.lua; inactive_pane_hsb below is not). OpenGL cannot
   -- choose an adapter; Optimus puts it on the dGPU here (nvidia-smi lists
   -- wezterm-gui).
   --
   -- To drop glass for WebGpu, set `front_end` at the top of this file to
   -- 'WebGpu': it picks up the Vulkan dGPU below. Vulkan ran 2h at ~750MB
   -- private bytes without the Dx12 leak described next.
   --
   -- Dx12 history, on nightly 20260917-114457-b09b56c2: WebGpu leaked committed
   -- memory at ~100MB/s until the GUI hung (AppHangB1): 67GB of private bytes
   -- with the system commit limit at 99%, past which Windows refuses to create
   -- processes at all. The symptoms did not look like a renderer bug -- every
   -- command a shell ran died with `permission denied` (MSYS maps the failed
   -- CreateProcess to EACCES), and the status bar RAM segment went blank
   -- because run_child_process could not spawn `ramload.exe` or the PowerShell
   -- fallback either. Growth was smooth, not stepped every
   -- `auto_rotate_interval`, so this is a per-frame reallocation of the
   -- background texture rather than the backdrop swap in utils/backdrops.lua --
   -- ~100MB/s over max_fps 60 is ~1.7MB a frame.
   --
   -- Two older WebGpu failures, still relevant: on the iGPU it stalls on every
   -- backdrop swap (it rebuilds the background texture per
   -- set_config_overrides), and on the dGPU it crashed when GHelper powered
   -- that off on battery.
   --
   -- When switching back, check the log for "No GPU adapters found" or
   -- "Preferred backend not available": `pick_manual` returns nil when the
   -- adapter is not enumerated, and WebGpu then chooses for itself -- which on
   -- Windows means Dx12, the path that leaked.
   front_end = front_end,
   webgpu_power_preference = 'HighPerformance',
   webgpu_preferred_adapter = vulkan_dgpu,
   -- webgpu_preferred_adapter = gpu_adapters:pick_manual('Dx12', 'DiscreteGpu'),
   -- webgpu_preferred_adapter = gpu_adapters:pick_manual('Dx12', 'IntegratedGpu'),
   -- Doubles as the pane split-line thickness: WezTerm draws dividers at
   -- `underline_height` with no separate setting. Raised from 1.5pt so the
   -- divider reads as a boundary; the cost is chunkier text underlines.
   underline_thickness = '2pt',
   warn_about_missing_glyphs = false,

   -- cursor
   -- The `cursor_blink_*` settings are inert under `SteadyBlock` — kept so
   -- switching to a `Blinking*` style just works. `animation_fps` drives only
   -- easing effects (blink, visual bell), not output rendering (`max_fps`), so
   -- its one consumer here is the bell fade below.
   animation_fps = 60,
   cursor_blink_ease_in = 'EaseOut',
   cursor_blink_ease_out = 'EaseOut',
   default_cursor_style = 'SteadyBlock',
   cursor_blink_rate = 650,

   -- color scheme
   colors = colors,

   background = initial_background,

   -- Visual bell. Shells ring on a no-match Tab or a Backspace on an empty line,
   -- so this fires often -- a short dim pulse, not a strobe. Claude Code rings
   -- no bell here: its `ghostty` notification channel sends OSC 777, which
   -- WezTerm turns straight into a Windows toast. If a busy backdrop swallows
   -- the flash, switch `target` to 'CursorColor', which cannot be washed out.
   visual_bell = {
      fade_in_function = 'EaseOut',
      fade_in_duration_ms = 75,
      fade_out_function = 'EaseIn',
      fade_out_duration_ms = 150,
      target = 'BackgroundColor',
   },

   -- Scrollbar: off, because it carries no signal here. Alt-screen TUIs (yazi,
   -- lazygit) have no scrollback so the thumb fills the track; Claude Code
   -- renders inline and is scrolled with its own keys. Hiding it conditionally
   -- is impossible -- every pane is a ClientPane, whose `is_alt_screen_active()`
   -- is hardcoded false (see the scroll bindings in config/bindings.lua).
   -- Scrolling still works: Shift+PgUp/PgDn, Shift+Home/End, Alt+PgUp/PgDn.
   enable_scroll_bar = false,

   -- tab bar
   enable_tab_bar = true,
   hide_tab_bar_if_only_one_tab = false,
   use_fancy_tab_bar = false,
   tab_bar_at_bottom = false,
   tab_max_width = 25,
   show_tab_index_in_tab_bar = false,
   switch_to_last_active_tab_when_closing_tab = true,

   -- command palette
   command_palette_fg_color = p.lavender,
   command_palette_bg_color = p.crust,
   command_palette_font_size = 12,
   command_palette_rows = 25,

   -- character selector
   char_select_fg_color = p.lavender,
   char_select_bg_color = p.crust,
   char_select_font_size = 12,

   -- pane selector (the big overlay digits)
   pane_select_fg_color = p.crust,
   pane_select_bg_color = p.peach,
   pane_select_font_size = 36,

   -- window
   -- Symmetric because the scrollbar is off. The bar draws INSIDE the right
   -- padding, so restore a wider `right` alongside any `enable_scroll_bar`.
   window_padding = {
      left = 12,
      right = 12,
      top = 10,
      bottom = 7.5,
   },
   window_background_opacity = 1.0,
   -- Acrylic while focus-mode glass is on (Alt+Ctrl+b), otherwise off. The
   -- glass needs the OpenGL front end above: see utils/backdrops.lua.
   win32_system_backdrop = backdrops:system_backdrop(),
   -- The native title bar, NOT 'INTEGRATED_BUTTONS|RESIZE' or 'RESIZE'. Both of
   -- those drop the native title bar, and WezTerm on Windows then creates every
   -- window too tall: `create_window` sizes it with AdjustWindowRectEx, which
   -- adds the caption and top frame (31px at 96 dpi), while WM_NCCALCSIZE hands
   -- that strip to the client area. 31px is one extra 20px row.
   --
   -- A local window never notices. A window attaching to the mux server does:
   -- its panes already exist, so every attach resized every pane -- 70 -> 71 ->
   -- 70 rows within 150ms when the window was then maximized, and one row
   -- taller for good on each attach when it was not. TUIs caught mid-draw came
   -- out mangled, and zsh under MSYS misses some of those resizes outright (see
   -- the size re-read in fleet's Windows zshrc).
   --
   -- Measured over three attaches each, restored and maximized: integrated
   -- buttons resized the pane every time, the native title bar never. No
   -- setting compensates -- padding, borders and the tab bar are counted the
   -- same way at creation and at layout. Do not switch back until
   -- window/src/os/windows/window.rs stops adding the caption for windows that
   -- have no native title bar.
   window_decorations = 'TITLE|RESIZE',
   adjust_window_size_when_changing_font_size = false,
   window_close_confirmation = 'NeverPrompt',
   -- stylua: ignore
   tab_bar_style = {
      new_tab               = wezterm.format({ { Foreground = { Color = p.text } },  { Text = ' ' .. wezterm.nerdfonts.md_plus .. ' ' } }),
      new_tab_hover         = wezterm.format({ { Foreground = { Color = p.green } }, { Text = ' ' .. wezterm.nerdfonts.md_plus .. ' ' } }),
   },
   window_frame = {
      active_titlebar_bg = p.ui.titlebar,
      inactive_titlebar_bg = p.ui.titlebar,
      font = wezterm.font({ family = 'JetBrainsMono Nerd Font', weight = 'Bold' }),
      font_size = 11.0,
   },
   -- Inactive panes. HSV multipliers (1.0 = unchanged), applied per-quad.
   --
   -- IMPORTANT: WezTerm only dims a pane's background rectangle when no window
   -- background layer is set (`if self.window_background.is_empty()`). This
   -- config always sets one, focus mode included, so these values reach glyphs
   -- and cell backgrounds ONLY -- pane regions stay pixel-identical. Hence the
   -- hard numbers: all the difference has to be carried by the text. The other
   -- active-pane cues are `colors.split` and `colors.cursor_border`.
   --
   -- Two region-level approaches were tried and dropped: removing the focus-mode
   -- background layer (forces focus mode off pure black, and does nothing under
   -- a backdrop image), and a spotlight overlay (correct, but WezTerm has no
   -- pane-focus event, so it needed a repaint poll and was too laggy).
   inactive_pane_hsb = {
      saturation = 0.55,
      brightness = 0.5,
   },
}
