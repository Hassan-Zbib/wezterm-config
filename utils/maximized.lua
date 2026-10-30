---Window id -> true while a window is held maximized, whether by Alt+Ctrl+Enter
---(config/bindings.lua) or on attach (events/gui-attached.lua). Shared so the
---toggle restores a window that attach maximized instead of maximizing it a
---second time, and so Alt+-/= stay frozen on it. Per window, so maximizing one
---window does not flip the toggle or freeze Alt+-/= in another.
---@type table<integer, true>
return {}
