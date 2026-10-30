# WezTerm Config — Windows Setup

A modular WezTerm configuration for Windows, built on top of [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config).

Themed with **Catppuccin Macchiato** throughout — terminal, prompt, and status bar.

---

## Features

- **Background image carousel** (16 included) — `Alt+b` toggles focus mode (no image), which shows Acrylic glass by default (`Alt+Ctrl+b` switches to a solid dark background)
- **Powerline Starship prompt** — git status, language versions, command duration
- **Fastfetch system info** on demand (`ff`) — categorized with bordered labels, Catppuccin colors
- **Command palette** with all custom commands — search any action by name (F8)
- **Shell integration** (OSC 7 + OSC 133) for Git Bash, pwsh, and WSL — CWD tracking
- **Kitty keyboard protocol** — Shift+Enter for multi-line input
- **Yazi file manager** integrated with auto-cd on quit
- **Session persistence** — save/restore pane splits, directories, sub-shells (pwsh, wsl), and TUI apps (claude, lazygit, lazyssh, yazi, btop)
- **SSH host selector** — fuzzy-search `~/.ssh/config` hosts (F7)
- **WSL support** — open WSL tabs alongside Git Bash
- **Tab bar at bottom** with active key-table indicator in left status
- **CLI toolbox** — lazygit, lazyssh, eza, btop, glow, and UniGetUI pre-configured with aliases
- **Dotbot-managed dotfiles** — one command to symlink all configs

---

## Prerequisites

Install all of the following before cloning.

| Tool | Install |
|------|---------|
| [WezTerm Nightly](https://wezfurlong.org/wezterm/nightlies.html) | Download `.exe` installer from site |
| [PowerShell 7](https://github.com/PowerShell/PowerShell) | `winget install Microsoft.PowerShell` |
| [Git for Windows](https://gitforwindows.org/) | `winget install Git.Git` |
| [JetBrainsMono Nerd Font](https://www.nerdfonts.com/) | `winget install DEVCOM.JetBrainsMonoNerdFont` |
| [Starship](https://starship.rs/) | `winget install Starship.Starship` |
| [Yazi](https://yazi-rs.github.io/) | `winget install sxyazi.yazi` |
| [Fastfetch](https://github.com/fastfetch-cli/fastfetch) | `winget install Fastfetch-cli.Fastfetch` |

> Git for Windows provides the Git Bash shell used as the default.

### Optional CLI Tools

These tools are pre-configured with aliases in `.bashrc` and `.zshrc`. Install whichever you want. A few (atuin, fzf-tab, carapace) are wired into zsh only — the Alias column lists the key binding where a tool has no command alias:

| Tool | Install | Alias | Description |
|------|---------|-------|-------------|
| [Lazygit](https://github.com/jesseduffield/lazygit) | `winget install JesseDuffield.lazygit` | `lg` | Terminal UI for Git |
| [Lazyssh](https://github.com/Adembc/lazyssh) | Download from [releases](https://github.com/Adembc/lazyssh/releases/latest) → place in `bin/lazyssh.exe` | `lssh` | Terminal UI for SSH host management |
| [eza](https://github.com/eza-community/eza) | `winget install eza-community.eza` | `ls`, `la`, `ll`, `lt` | Modern `ls` with icons, git status, and tree view |
| [btop](https://github.com/aristocratos/btop4win) | `winget install aristocratos.btop4win` | `btop`, `bt` | Interactive system monitor (CPU, RAM, disk, network) |
| [Glow](https://github.com/charmbracelet/glow) | `winget install charmbracelet.glow` | `glow` | Render Markdown files in the terminal |
| [UniGetUI](https://github.com/marticliment/UniGetUI) | `winget install Devolutions.UniGetUI` | `pkgs` | GUI for managing winget/scoop/choco/pip/npm packages |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `winget install ajeetdsouza.zoxide` | `z` | Smarter `cd` — frecency-based directory jumper |
| [fzf](https://github.com/junegunn/fzf) | `winget install junegunn.fzf` | — | General-purpose fuzzy finder for the terminal |
| [atuin](https://atuin.sh) | `winget install Atuinsh.Atuin` | `Ctrl+R`, `↑` | Shell history in SQLite — one store for every shell, with exit code, duration and directory per command |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `winget install BurntSushi.ripgrep.MSVC` | — | Fast recursive search that skips `.gitignore`d files; `grep` is left as-is, since their flags differ |
| [LazySkills](https://lazyskills.xyz/) | `npm install -g lazyskills` or `scoop install alpha-innovation-labs/lazyskills` | `lazyskills` | TUI for discovering and managing coding agent skills |

---

## Setup

### 1. Enable Developer Mode

**Settings → System → For developers → Developer Mode → On**

This allows symlink creation without admin privileges.

### 2. Clone the repository

```bash
git clone --recursive https://github.com/Hassan-Zbib/wezterm-config ~/Desktop/GitHub/wezterm-config
```

> If you clone to a different location, update the config path in `home/.wezterm.lua`.

### 3. Install (symlink all configs)

> [!WARNING]
> **`./install` replaces your existing dotfiles, and does not back them up.**
> Dotbot runs with `force: true`, so every target in the table below is deleted
> and replaced with a symlink into this repo — including `~/.gitconfig` (which
> carries **someone else's** name and email), `~/.bashrc`, `~/.zshrc`,
> `~/.vimrc`, and your PowerShell profile. The `force` is deliberate: it is what
> lets a re-run repair a link that another tool overwrote with a real file.
>
> If you have dotfiles you care about, back them up first:
>
> ```bash
> mkdir -p ~/dotfiles-backup
> for f in .wezterm.lua .bashrc .bash_profile .zshrc .zprofile .zshenv \
>          .zsh_plugins.txt .inputrc .gitconfig .vimrc; do
>    [ -e "$HOME/$f" ] && cp -L "$HOME/$f" ~/dotfiles-backup/
> done
> cp -rL ~/.config ~/dotfiles-backup/.config 2>/dev/null
> ```
>
> To preview what would change without touching anything, dry-run it:
> `./install --only link --dry-run`

```bash
cd ~/Desktop/GitHub/wezterm-config
./install
```

This uses [Dotbot](https://github.com/anishathalye/dotbot) to create symlinks from `~` to the repo:

| Repo File | Symlinked To |
|-----------|-------------|
| `home/.wezterm.lua` | `~/.wezterm.lua` |
| `home/.bashrc` | `~/.bashrc` |
| `home/.bash_profile` | `~/.bash_profile` |
| `home/.gitconfig` | `~/.gitconfig` |
| `home/.config/starship.toml` | `~/.config/starship.toml` |
| `home/.config/git/ignore` | `~/.config/git/ignore` |
| `home/.config/fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` |
| `home/.config/eza/theme.yml` | `~/.config/eza/theme.yml` |
| `home/AppData/Roaming/yazi/config/yazi.toml` | `~/AppData/Roaming/yazi/config/yazi.toml` |
| `home/AppData/Roaming/yazi/config/theme.toml` | `~/AppData/Roaming/yazi/config/theme.toml` |
| `home/AppData/Roaming/yazi/config/keymap.toml` | `~/AppData/Roaming/yazi/config/keymap.toml` |
| `home/AppData/Roaming/yazi/config/init.lua` | `~/AppData/Roaming/yazi/config/init.lua` |
| `home/Documents/PowerShell/Microsoft.PowerShell_profile.ps1` | `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1` |
| `home/.config/wsl/wezterm-integration.bash` | `~/.config/wsl/wezterm-integration.bash` |

Edits to any file (from either path) take effect immediately — there's only one copy.

### 4. Restart WezTerm

WezTerm auto-loads `~/.wezterm.lua` on startup. Run `ff` in a new tab to see the system info panel.

---

## Repository Structure

```
wezterm-config/
├── home/                           # Dotfiles (symlinked to ~ by dotbot)
│   ├── .wezterm.lua                #   → ~/.wezterm.lua
│   ├── .bashrc                     #   → ~/.bashrc
│   ├── .bash_profile               #   → ~/.bash_profile
│   ├── .gitconfig                  #   → ~/.gitconfig
│   ├── Documents/
│   │   └── PowerShell/
│   │       └── Microsoft.PowerShell_profile.ps1  # → ~/Documents/PowerShell/...
│   └── .config/
│       ├── starship.toml           #   → ~/.config/starship.toml
│       ├── git/
│       │   └── ignore              #   → ~/.config/git/ignore
│       ├── fastfetch/
│       │   └── config.jsonc        #   → ~/.config/fastfetch/config.jsonc
│       └── wsl/
│           └── wezterm-integration.bash  # → ~/.config/wsl/wezterm-integration.bash
│
├── config/
│   ├── appearance.lua              # Opacity, tab bar, cursor, window frame
│   ├── bindings.lua                # All keyboard & mouse shortcuts
│   ├── domains.lua                 # WSL domain definitions
│   ├── fonts.lua                   # Font family and size
│   ├── general.lua                 # Scrollback, kitty keyboard, hyperlinks, default cwd
│   └── launch.lua                  # Default shell (Git Bash)
│
├── events/
│   ├── augment-command-palette.lua # Custom commands in Command Palette (F8)
│   ├── gui-attached.lua            # Maximize or centre the startup window without resizing its panes
│   ├── left-status.lua             # Leader key / key-table indicator
│   ├── right-status.lua            # Workspace, background state, clock, RAM, battery
│   ├── tab-title.lua               # Tab title formatting
│   ├── new-tab-button.lua          # Custom new-tab button
│   └── window-title.lua            # Window title (active pane name)
│
├── utils/
│   ├── actions.lua                 # Actions shared by key bindings and the palette
│   ├── backdrops.lua               # Background image manager
│   ├── cells.lua                   # Status bar segment builder
│   ├── gpu-adapter.lua             # GPU auto-selection for WebGPU
│   ├── math.lua                    # Math helpers
│   ├── maximized.lua               # Which windows are held maximized (shared state)
│   ├── opts-validator.lua          # Config validation
│   ├── platform.lua                # OS detection
│   ├── sessions.lua                # Session save/restore
│   └── ssh-hosts.lua               # SSH config parser + selector
│
├── colors/
│   └── custom.lua                  # Catppuccin Macchiato color overrides
│
├── backdrops/                      # Background wallpaper images
├── scripts/
│   └── cheatsheet.py               # F1 shortcut reference — interactive tabbed pager (Python)
│
├── dotbot/                         # Dotbot submodule (symlink manager)
├── install                         # Bootstrap script — run to set up symlinks
├── install.conf.yaml               # Dotbot link definitions
└── fastfetch-logo.txt              # ASCII logo for fastfetch
```

---

## Keyboard Shortcuts

> **Windows key mapping:** `Super` = `Alt` · `Super+Rev` = `Alt+Ctrl`

Press `F1` to open the full cheat sheet inside WezTerm, or `F8` to search all commands by name.

The cheat sheet is a tabbed pager — one section per screen. `←`/`→` (or `h`/`l`, `Tab`) cycles, `1`–`9` jumps straight to a section, `↑`/`↓` scrolls a long page, and `q` or `Esc` closes the tab.

Press `/` to search every shortcut at once. Results are filtered as you type and show the section, panel, key and description; `↑`/`↓` picks one and `Enter` jumps to the section it lives in. Tool names work too — searching `lazygit`, `eza` or `zoxide` finds the rows under those headings.

### Quick Actions

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `F1` | Cheat Sheet | `F11` | Fullscreen |
| `F2` | Copy Mode | `F12` | Debug Overlay |
| `F3` | Launcher Menu | `F7` | SSH Host Selector |
| `F4` | Fuzzy Tabs | `F8` | Command Palette |
| `F5` | Search / switch workspace | `F6` | *(unbound)* |
| `Shift+F5` | New workspace | `Ctrl+F5` | Rename workspace |
| `F9` | Save Session | `F10` | Restore Session |
| `Shift+F10` | Save Session (Named) | `Ctrl+F10` | Delete Session |
| `Alt+f` | Search | `Alt+Ctrl+u` | Open URL |
| `Ctrl+Shift+C` | Copy | `Ctrl+Shift+V` | Paste |
| `Middle-click` | Copy | `Right-click` | Paste |
| `Alt+Shift+V` | Paste image as file path | `Ctrl+Shift+R` | Reload config |

### Cursor Movement

| Key | Action |
|-----|--------|
| `Alt+←` | Jump to line start |
| `Alt+→` | Jump to line end |
| `Shift+Enter` | New line without submitting |
| `Alt+Backspace` | Delete word left |
| `Ctrl+Shift+Backspace` | Clear whole line |

### Tabs

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Alt+t` | New Tab (default domain) | `Alt+[` | Previous Tab |
| `Alt+Ctrl+t` | New Tab (local, throwaway) | `Alt+]` | Next Tab |
| `Alt+Ctrl+Shift+t` | New Tab (WSL Ubuntu) | `Ctrl+Shift+←` | Move Tab Left |
| `Alt+Ctrl+w` | Close Tab | `Ctrl+Shift+→` | Move Tab Right |
| `Alt+0` | Rename Tab | `Alt+Ctrl+0` | Reset Tab Title |
| `Alt+Ctrl+9` | Toggle Tab Bar | `Alt+Ctrl+8` | Flip Tab Bar (top/bottom) |

### Workspaces

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `F5` | Search / switch workspace | `Shift+F5` | Create new workspace (named) |
| `Ctrl+F5` | Rename current workspace | | |
| `Alt+Ctrl+[` | Previous workspace | `Alt+Ctrl+]` | Next workspace |

### Panes

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Alt+\` | Split Down (pane below) | `Alt+Ctrl+↑` | Focus Up |
| `Alt+Ctrl+\` | Split Right (pane beside) | `Alt+Ctrl+↓` | Focus Down |
| `Alt+w` | Close Pane | `Alt+Ctrl+←` | Focus Left |
| `Alt+Enter` | Zoom Pane | `Alt+Ctrl+→` | Focus Right |
| `Alt+Ctrl+p` | Swap Panes | `Alt+Shift+↑↓←→` | Resize 2 cells |

### Scrolling

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Shift+PgUp` | Scroll Page Up | `Shift+PgDn` | Scroll Page Down |
| `Alt+PgUp` | Scroll Up 5 lines | `Alt+PgDn` | Scroll Down 5 lines |
| `Shift+Home` | Scroll to Top | `Shift+End` | Scroll to Bottom |

> Scrolling lives on a modifier. Bare `PgUp` / `PgDn` / `Home` / `End` are left
> unbound on purpose so they reach the application — Claude Code's transcript,
> yazi, vim, less, and zsh's own line-start / line-end.
>
> This used to be decided at runtime by asking whether the pane had scrollback,
> on the theory that full-screen apps run on the alternate screen and so have
> none. Claude Code breaks that theory: it renders inline on the primary screen,
> so the pane always had scrollback and `PgUp` always went to WezTerm instead.
> A modifier is deterministic and matches the xterm convention.
>
> `Shift+↑` / `Shift+↓` prompt jumping is unavailable: `ScrollToPrompt` walks
> OSC 133 semantic zones, which do not cross the mux boundary
> ([wezterm#2880](https://github.com/wezterm/wezterm/issues/2880)).

### Background Images

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Alt+/` | Random Image | `Alt+Ctrl+/` | Browse & Select (live preview) |
| `Alt+Ctrl+,` | Previous Category | `Alt+Ctrl+.` | Next Category |
| `Alt+,` | Overlay Opacity − (glass tint −10% in focus) | `Alt+.` | Overlay Opacity + (glass tint +10% in focus) |
| `Alt+b` | Toggle Focus Mode (no image) | `Alt+r` | Toggle Auto-Rotate |
| `Alt+Ctrl+b` | Toggle Glass / Solid (focus mode, glass by default) | | |

> **Glass needs the OpenGL front end** (`config/appearance.lua`). WebGpu stays
> opaque. Leave NVIDIA's **Vulkan/OpenGL present method** for `wezterm-gui.exe`
> on **Auto**: "Prefer native" makes WebGpu translucent too, but it also makes
> the tab bar flash and breaks double-click-to-maximize.
>
> The glass tint starts at 70%. `Alt+,` / `Alt+.` step it by 10% in focus mode,
> and the level is saved to `~/.config/wezterm/glass-tint`.

### Font & Window

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Alt+=` | Grow Window | `Alt+n` | New Window |
| `Alt+-` | Shrink Window | `Alt+Ctrl+Enter` | Maximize |
| `F11` | Fullscreen | `Ctrl+Shift+R` | Reload Config |

Font size lives behind the leader key — see [Advanced Modes](#advanced-modes).

### File Manager (yazi)

Run `yy` at a shell prompt — a wrapper around `yazi` that auto-cds to the
selected directory when you quit. It is also in the command palette
(`F8`) as **Open File Manager (yazi)**. There is no dedicated
keybinding: a binding could only type `yy` into the pane, which is junk input
anywhere other than a prompt.

Themed with Catppuccin Macchiato. Plugins: `git.yazi` (git status in file list), `starship.yazi` (starship status bar).

#### Navigation

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `↑`/`k` | Move up | `↓`/`j` | Move down |
| `←`/`h` | Go to parent | `→`/`l` | Enter / open |
| `gg` | Top of list | `G` | Bottom of list |
| `PgUp` | Full page up | `PgDn` | Full page down |
| `Ctrl+PgUp` | Half page up | `Ctrl+PgDn` | Half page down |
| `H` | History back | `L` | History forward |
| `~` | Go to home | | |

#### File Operations

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `y` | Copy (yank) | `x` | Cut |
| `p` | Paste | `d` | Move to trash |
| `D` | Delete permanently | `r` | Rename |
| `a` | Create file/dir (end with `/` for dir) | | |

#### Selection

| Key | Action |
|-----|--------|
| `Space` | Toggle select |
| `v` | Visual select mode |
| `V` | Select all |
| `u` | Deselect all |

#### Search, Tabs & More

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `/` | Search | `n`/`N` | Next / Prev match |
| `f` | Filter list | `.` | Toggle hidden files |
| `Tab` | Toggle preview | `w` | Task manager |
| `t` | New tab | `[`/`]` | Prev / Next tab |
| `1`–`9` | Go to tab N | | |
| `e` | Open in editor (vim) | `!` | Open shell here |
| `z` | Jump with zoxide | `q`/`Q` | Quit / Quit (no cd) |

### Advanced Modes

**Leader key:** `Alt+Ctrl+Space`, then press:

| Key | Mode |
|-----|------|
| `f` | **Font Resize** — `↑`/`↓` to resize, `r` to reset, `Esc` to exit |
| `p` | **Pane Resize** — `↑`/`↓`/`←`/`→` to resize, `Esc` to exit |

---

## CLI Tools & Aliases

The `.bashrc` configures the following aliases:

| Alias | Description |
|-------|-------------|
| `ls` | List with icons, dirs first, git repo status, color-scaled |
| `la` | Same as `ls` but includes hidden files |
| `ll` | Long format with git status per file, header, dirs first, includes hidden files |
| `lt` | Tree view (2 levels deep) |
| `lg` | Lazygit — terminal UI for Git |
| `bt` | btop4win — interactive system monitor |
| `pkgs` | UniGetUI — GUI package manager |
| `glow` | Markdown viewer/browser |
| `yy` | Yazi with auto-cd — cd to selected dir on quit |

All `ls`/`la`/`ll`/`lt` aliases accept extra flags, e.g. `ll -s size` or `lt --level=3`. Themed with Catppuccin Macchiato via `~/.config/eza/theme.yml`.

### Lazygit Quick Reference

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Space` | Stage/unstage file | `c` | Commit |
| `P` | Push | `p` | Pull |
| `Enter` | Expand file / view diff | `[ / ]` | Switch panels |
| `/` | Filter list | `?` | Keybindings help |
| `x` | Open actions menu | `+` | Next screen mode |
| `s` | Stash changes | `S` | View stash entries |
| `n` | New branch | `r` | Rebase options |
| `M` | Merge into current | `z` | Undo (via reflog) |
| `q` | Quit | | |

---

## System Info Panel

Run `ff` (alias for `fastfetch`) to show a categorized system info panel from [Fastfetch](https://github.com/fastfetch-cli/fastfetch). Nothing runs it automatically — new windows, tabs and splits all start clean.

```
╭───────────────╮
│ 󰀄 user     │  Hasan@LAPTOP
├───────────────┤
│ 󰍲 os       │  Windows 11 Home x86_64
│ 󰌢 host     │  ROG Zephyrus G15
│ 󰒓 kernel   │  WIN32_NT 10.0.26200
│ 󰅐 uptime   │  2 days, 10 hours
│ 󰃯 date     │  2026-03-08 03:25
├───────────────┤
│ 󰆍 term     │  WezTerm
│ 󱆃 shell    │  bash 5.2.37
│ 󰍹 display  │  1920x1080, 165 Hz
├───────────────┤
│ 󰻠 cpu      │  AMD Ryzen 9 5900HS
│ 󰍛 gpu      │  NVIDIA RTX 3070
│ 󰑭 memory   │  9.7 / 15.4 GiB (63%)
│ 󰓡 swap     │  0.5 / 8.0 GiB (6%)
│ 󰋊 disk     │  534 / 930 GiB (57%)
│ 󰈀 network  │  192.168.18.5/24
├───────────────┤
│ 󰡨 docker   │  29.2.1
│ 󰸏 aws      │  2.34.2
╰───────────────╯
```

- Themed with **Catppuccin Macchiato** colors and bordered label boxes
- Custom Berserk Brand of Sacrifice ASCII logo
- Config symlinked to `~/.config/fastfetch/config.jsonc`

---

## Status Bar

**Left status** — shows the active key-table name or a leader key indicator when pressed. Shows `F1:help` hint otherwise.

**Right status** — rendered by `events/right-status.lua`:
- Active workspace name
- Background category (focus mode off, more than one category)
- Focus mode indicator
- Glass icon, just left of the focus indicator (only while glass is on); shows the tint level for 2s after `Alt+,` / `Alt+.`
- Overlay opacity and auto-rotate state (focus mode off)
- 12-hour clock
- RAM usage
- Battery level

---

## Starship Prompt

The prompt uses the Catppuccin Macchiato powerline preset, showing:

- OS icon + username
- Current directory
- Git branch + status
- Active language versions (Node, Python, Rust, Go, etc.)
- AWS profile + region (when active)
- Kubernetes context + namespace (when active)
- Terraform version + workspace (when in a TF directory)
- Command duration (for commands that take a while)

Config symlinked to `~/.config/starship.toml`.

---

## Customization

### Repo location

`~/.wezterm.lua` has a `config_path` variable at the top. Change it if you clone to a different path.

### Default working directory

New windows and tabs open in `~/Desktop/GitHub` by default. Change in `config/general.lua`:
```lua
default_cwd = wezterm.home_dir .. '/Desktop/GitHub'
```

### Window opacity

In `config/appearance.lua`:
```lua
window_background_opacity = 0.85  -- slight depth effect; 1.0 = fully opaque
```

### Background images

Add `.jpg`, `.png`, or `.gif` files to the `backdrops/` folder. They are auto-loaded on next WezTerm start. Use `Alt+/` to cycle randomly or `Alt+Ctrl+/` to browse.

### Default shell

In `config/launch.lua`:
```lua
-- Git Bash (default)
options.default_prog = { 'C:\\Program Files\\Git\\bin\\bash.exe', '--login' }

-- PowerShell 7
options.default_prog = { 'pwsh.exe', '-NoLogo' }
```

### Font

In `config/fonts.lua`:
```lua
font = wezterm.font({ family = 'JetBrainsMono Nerd Font', weight = 'Bold' })
font_size = 11.0
```

### WSL

In `config/domains.lua`, update the distribution name to match your installed WSL distro (run `wsl -l` to list available distros).

### Adding dotfiles

To track a new config file:
1. Copy it into `home/` mirroring its path under `~`
2. Add the link mapping to `install.conf.yaml`
3. Run `./install`

---

## Credits

- Base config: [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config)
- Dotfile management: [Dotbot](https://github.com/anishathalye/dotbot)
- Theme: [Catppuccin](https://github.com/catppuccin/catppuccin)
- System info: [Fastfetch](https://github.com/fastfetch-cli/fastfetch)
- Prompt: [Starship](https://starship.rs/)
- File manager: [Yazi](https://yazi-rs.github.io/)
- Git TUI: [Lazygit](https://github.com/jesseduffield/lazygit)
- SSH TUI: [Lazyssh](https://github.com/Adembc/lazyssh)
- Modern ls: [eza](https://github.com/eza-community/eza)
- System monitor: [btop4win](https://github.com/aristocratos/btop4win)
- Markdown viewer: [Glow](https://github.com/charmbracelet/glow)
- Package manager GUI: [UniGetUI](https://github.com/marticliment/UniGetUI)
- Directory jumper: [zoxide](https://github.com/ajeetdsouza/zoxide)
- Fuzzy finder: [fzf](https://github.com/junegunn/fzf)
- Agent skill manager: [LazySkills](https://lazyskills.xyz/)
