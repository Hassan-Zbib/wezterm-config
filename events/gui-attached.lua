local wezterm = require('wezterm')
local maximized = require('utils.maximized')
local mux = wezterm.mux

local M = {}

-- `wezterm connect` sizes the new window to fit the panes it attaches to, and
-- those keep whatever size the last window gave them. Windows then drops that
-- window at its cascade offset, so a full-screen-sized one opens hanging off the
-- right and bottom of the primary screen (measured: 1936x1116 at 156,156 on a
-- 1920x1080 panel). No config option reaches this: `initial_cols`/`initial_rows`
-- lose to the panes, and `--position` moves the window without shrinking it.
--
-- So once attached, fix the placement without changing the pane grid: maximize
-- a window that is about screen-sized -- its panes came from a maximized window,
-- so maximizing hands them back the same cells -- and only centre a smaller one.
--
-- "The same cells" holds only because the window has a native title bar: see
-- `window_decorations` in config/appearance.lua. Without one WezTerm opens the
-- window a row too tall, and the maximize below then turned every attach into
-- a 70 -> 71 -> 70 row bounce.
--
-- This used to resize every window to 80% of the screen, which shrank every pane
-- on every attach while its TUI was mid-draw. A shrink leaves a cursor aimed
-- past the new right edge parked one cell outside the pane (wezterm#8242), the
-- next print lands there, and no erase sequence reaches it: lazygit, btop and
-- Claude Code all showed text from the left margin stranded at the far right
-- until the pane shrank again.
--
-- Deferred because `gui-attached` fires before the window has finished
-- negotiating a size with the mux server: resizing at that instant changes the
-- OS window without the new size reaching the panes, leaving them at their old
-- size with the rest painted black. 0s showed that, 0.1s did not; 0.2s is that
-- threshold with margin. Maximizing resizes the OS window too, so it waits the
-- same.
local ATTACH_DELAY_SECS = 0.2
-- A window at least this share of the screen on either axis counts as
-- full-screen-sized and is maximized; anything smaller keeps its size.
local FULL_SHARE = 0.9

M.setup = function()
   wezterm.on('gui-attached', function(_domain)
      wezterm.time.call_after(ATTACH_DELAY_SECS, function()
         local screen = wezterm.gui.screens().main
         local workspace = mux.get_active_workspace()
         for _, window in ipairs(mux.all_windows()) do
            local gui_window = window:get_workspace() == workspace and window:gui_window()
            if gui_window then
               local dims = gui_window:get_dimensions()
               local width, height = dims.pixel_width, dims.pixel_height
               if width >= screen.width * FULL_SHARE or height >= screen.height * FULL_SHARE then
                  gui_window:maximize()
                  maximized[gui_window:window_id()] = true
               else
                  local x = screen.x + math.floor((screen.width - width) / 2)
                  local y = screen.y + math.floor((screen.height - height) / 2)
                  gui_window:set_position(x, y)
               end
            end
         end
      end)
   end)
end

return M
