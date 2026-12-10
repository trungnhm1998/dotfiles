# AGENTS.md

This is a personal dotfiles repository managing configurations for a complete development environment across macOS, Linux, and Windows. It emphasizes terminal-based tools, modal (vim) editing, and tiling window managers.

## Repository Overview

Terminal-centric configs, one repo, three OSes. Core stack:

- **Editors**: Neovim (LazyVim), IdeaVim, Zed, Jetbrains Editors Rider
- **Terminals**: Wezterm; Tmux (macOS/Linux only/WSL2)
- **Window managers**: Yabai + Hammerspoon (macOS), Komorebi (Windows)
- **Shell**: Zsh (custom `zshrc_manager.sh` entry point + `zshrc.sh`), PowerShell 7
- **Utilities**: Yazi (files), Lazygit, Starship (prompt), Zoxide (`cd`)

There is **no build/test system** — it's a configuration repo. "Validation" means syntax-checking scripts and verifying symlinks/configs load.

## Setup & Validation

**Deploy (installs packages, creates symlinks, sets env vars):**

```powershell
# Windows — run as Administrator in PowerShell 7+
.\deploy_windows.ps1                     # full: packages (core+dev+gamedev+comfort manifests), symlinks, env vars
.\deploy_windows.ps1 -IncludeOptional    # + optional manifest (launchers/chat/media), scoop muxers, kanata
.\deploy_windows.ps1 -Manifests core     # cherry-pick winget manifests (core, dev, gamedev, comfort, optional)
.\deploy_windows.ps1 -SkipPackages       # symlinks only
.\deploy_windows.ps1 -DryRun             # preview, no changes
```

```bash
./setup_mac.sh    # macOS: Homebrew packages, symlinks, services
./deploy.sh       # Linux/macOS universal: deps, oh-my-zsh, symlinks
```

Deploy scripts are **idempotent** — safe to re-run; they back up existing configs and support `-DryRun` where available. Never hardcode absolute paths; use `$HOME`, `$XDG_CONFIG_HOME`, `$env:APPDATA`.

**Update tools (Linux/macOS):**

```bash
./scripts/update-tools.sh            # binaries + fzf/zsh/tmux/Neovim plugins
./scripts/update-tools.sh --check    # report what is stale, change nothing
./scripts/update-tools.sh --bins     # binaries only
./scripts/update-tools.sh --plugins  # plugin managers only
```

Also runs at the end of `deploy.sh` / `setup_mac.sh`. Idempotent — anything already at
the latest upstream tag is skipped.

**Validate changes:**

```bash
bash -n script.sh && shellcheck script.sh    # shell scripts
nvim -c ':Lazy sync' -c ':checkhealth'        # Neovim plugins + health
bash scripts/sync-ai-configs.sh --check       # agent-config symlinks: MISSING/DRIFT, exit 1 on failure
```

`--check` is the cross-OS drift check for the AI-tool symlinks (works under git bash on
Windows, no Administrator needed — `deploy_windows.ps1` refuses to run unelevated even with
`-DryRun`). It reports only; run the script without flags to repair.

```powershell
Get-Command -Syntax .\deploy_windows.ps1      # PowerShell syntax
```

After editing: test the actual symlink creation, source shell configs to confirm no errors, and verify symlink targets still match the tables below.

## Architecture

### Windows Symlink Mappings

| Source | Target |
|--------|--------|
| `.config/nvim` | `$HOME\.config\nvim` |
| `.config/wezterm` | `$HOME\.config\wezterm` |
| `.config/windows-terminal/settings.json` | `$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` **and** `...\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json` (one shared settings file for both WT editions; Frappe scheme embedded in `schemes`; WT writes through the symlink, so UI edits in either edition show up in `git diff`; the old `Fragments\dotfiles` theme fragment is retired and removed by deploy) |
| `.config/komorebi` | `$HOME\.config\komorebi` |
| `.config/kanata` | `$HOME\.config\kanata` (Kanata 60%-keyboard remapper; **Windows uses `kanata.win.kbd`** — the macOS `kanata.kbd` has `fn`/media keys that won't compile here. Driver-free LLHOOK; "gaming" = `kanata.exe` stopped. Toggle: YASB `kanata_toggle` pill, `Hyper+G`, pwsh `kbd` (`-State`/`-Off`), or service-mode `g` (both). Startup is owned by the `dotfiles-profile-boot` profile task (work boots start it, gaming boots keep it off) — no standalone logon task.) |
| `.config/profile` | `$HOME\.config\profile` (gaming/work profile toggle — `profile-toggle.ps1` engine + `$Apps` table; entry points: pwsh `game`/`game -Off` (alias `ungame`, restores the pre-game snapshot at `~/.config/dotfiles/profile-snapshot.json`)/`work`, YASB pill, AHK service-mode `g`, Raycast. Marker `~/.config/dotfiles/profile` drives the `dotfiles-profile-boot` logon task; elevated ops via `dotfiles-profile-elevated`. Design: `docs/specs/2026-07-13-gaming-profile-design.md` + `docs/specs/2026-09-02-gaming-session-snapshot-design.md`) |
| `.config/textfix` | `$HOME\.config\textfix` (Hyper+E rewrites the selected text: `textfix.ahk`, `#Include`d by `komorebi.ahk`, calls `textfix.ps1` -> `claude -p --model haiku`, falling back to the local llama-swap model on 8090 (needs `ai on`). Design: `docs/superpowers/specs/2026-12-10-textfix-design.md`) |
| `.config/wsl/wslconfig` | `$HOME\.wslconfig` (WSL2 VM limits: 24GB/12cpu, dropcache reclaim; applies after `wsl --shutdown`) |
| `.config/bf6/user.cfg` | `$HOME\Documents\Battlefield 6\settings\steam\user.cfg` (BF6 console cvars: single-number FPS overlay top-right, motion blur and DOF off. PROFSAVE graphics keys are patched separately by `.config/bf6/bf6-settings.ps1`, not symlinked, because BF6 rewrites that file. Design: `docs/specs/2026-07-31-bf6-competitive-config-design.md`) |
| `.config/yasb` | `$HOME\.config\yasb` (Windows status bar; reload with `yasbc reload`; `Hyper+B` / pwsh `bar` toggle the bar AND komorebi's work-area offsets via `yasb-toggle.ps1` — offsets read live from komorebi.json) |
| `.config/zellij` | `$HOME\.config\zellij` (via `ZELLIJ_CONFIG_DIR`; note: layout pickers need `layout_dir` set in config.kdl — Zellij's `read_dir` won't enumerate custom layouts through a Windows symlink) |
| `.config/psmux` | `$HOME\.config\psmux` (psmux — native-Windows tmux; reads tmux-syntax config but **not** TPM plugins. Launch via `tmux`/`psmux`/`pmux` from the pwsh profile, which sets the `mux_prog=psmux` user var so `wezterm.lua` hands over `Ctrl+Space`. Manual launch only — no auto-attach.) |
| `.config/yazi` | `$env:APPDATA\yazi\config` (note: different from XDG) |
| `.config/lazygit` | `$env:APPDATA\lazygit` |
| `.config/starship.toml` | `$HOME\.config\starship.toml` |
| `.config/powershell/Microsoft.PowerShell_profile.ps1` | `$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` (profile embeds the `Microsoft.Coreutils` DO-NOT-MODIFY shim block — interactive rewrite of unix commands to `C:\Program Files\coreutils\cmd\*.cmd`; `ls`/`la` are pulled from its rewrite set right after the block so eza keeps them. Coreutils installer/updates rewrite the live file and **break this symlink** — diff live vs repo, merge, re-link after coreutils updates.) |
| `.ideavimrc` | `$HOME\.ideavimrc` |
| `zed/settings.windows.json` | `$env:APPDATA\Zed\settings.json` |
| `zed/keymap.json` | `$env:APPDATA\Zed\keymap.json` |
| `ai/AGENTS.md` (canonical global agent instructions) | `$HOME\.claude\CLAUDE.md`, `$HOME\.codex\AGENTS.md`, `$HOME\.config\opencode\AGENTS.md`, `$HOME\.pi\agent\AGENTS.md`, `$HOME\.copilot\copilot-instructions.md` (Copilot's native personal-instructions filename — not `AGENTS.md`). No `$HOME\.claude\AGENTS.md`: [Claude Code reads `CLAUDE.md`, not `AGENTS.md`](https://code.claude.com/docs/en/memory#agents-md). **Cursor gets nothing** — its User Rules live in a settings DB with no file to link (`~/.cursor/rules/*.mdc` is an [unimplemented feature request](https://forum.cursor.com/t/support-for-cursor-rules-for-global-mdc-rules/144819)), so Cursor is synced by hand with `ccrules` / `scripts/copy-agents-rules.sh` and drifts silently until you re-run it. |
| `ai\pi\extensions\windows-powershell-bash.ts` | `$HOME\.pi\agent\extensions\windows-powershell-bash.ts` (Windows: PowerShell-first pi shell; requires `npm:pi-powershell` in pi settings) |
| `ai/claude/` (settings.json, agents, commands, hooks, skills, themes) | `$HOME\.claude\…` |
| `.config/opencode/opencode.jsonc` | `$HOME\.config\opencode\opencode.jsonc` |

**Environment Variables (set by deploy script):** `XDG_CONFIG_HOME` → `$HOME\.config`; `KOMOREBI_CONFIG_HOME` → `$HOME\.config\komorebi`.

### Platform-Specific Workflows

**macOS/Linux:** Tmux-centric workflow

- Tmux for terminal multiplexing with TPM plugin manager
- vim-tmux-navigator for Ctrl+hjkl navigation across tmux panes and vim splits
- Zsh auto-attaches to tmux session (skipped in IDE terminals)

**Windows:** Wezterm-centric workflow (no tmux)

- Wezterm workspaces replace tmux sessions (create/switch: `Leader+w` by name, `Leader+f` fuzzy, `Leader+Shift+S` list, `Leader+(`/`Leader+)` cycle)
- **Persistence:** a local `wezterm-mux-server` (unix domain `unix`) keeps shells + their live processes alive across closing WezTerm; **reattach by reopening WezTerm** (auto-connects via `default_gui_startup_args`, non-WSL only), or `wezterm connect unix`. `Leader+d` detaches; closing the window detaches silently (`window_close_confirmation='NeverPrompt'`). Does NOT survive a reboot. Zellij stays opt-in via the `zj` wrapper for the gaps (any-terminal/SSH attach, reboot-restore). Requires WezTerm nightly. The Claude badge/focus cache is namespaced by the stable mux socket tag `sock` (see `[[WezTerm Multiplexer Persistence on Windows]]`).
- Leader key: `Ctrl+Space` (1 second timeout)
- vim-smart-splits plugin enables Ctrl+hjkl navigation between Wezterm panes and Neovim splits
- Key bindings: `Leader+v` (hsplit), `Leader+s` (vsplit), `Leader+x` (close pane), `Leader+t` (new tab), `Leader+d` (detach mux), `Leader+1-9` (switch tabs)
- **psmux** (native-Windows tmux) is a **manual-launch** mux for Claude Code agent-team panes — type `tmux`/`psmux`/`pmux` (pwsh wrappers) to start it. It reads `.config/psmux/psmux.conf` (portable tmux keybindings; TPM plugins unsupported), and its `Ctrl+Space` prefix is handed over by `wezterm.lua` via the `mux_prog=psmux` user var (same yield as Zellij/ssh/wsl). No auto-attach; distinct from the WezTerm-mux default lane and opt-in Zellij.

### Window Management

- **macOS:** Yabai (tiling) + **Hammerspoon** (Hyper/Meh hotkeys + resize/service modes + OSD + **stackline** stacking overlay — floating per-window pills with app icons, Frappe Mauve focus; skhd retired) + SketchyBar (status bar)
- **Windows:** Komorebi (tiling) + per-monitor status bars. Start with `komorebic start`. Config requires `KOMOREBI_CONFIG_HOME` env var pointing to `$HOME\.config\komorebi`

### Editor Stack

- **Neovim:** LazyVim framework with Lazy.nvim plugin manager. `.config/nvim/init.lua` bootstraps LazyVim; plugins in `.config/nvim/lua/plugins/` (one file per plugin group); run `:Lazy sync` after install.
- **Wezterm:** Primary terminal, Lua config at `.config/wezterm/wezterm.lua`
- **Claude Code skills:** `~/.claude/skills` is a **real directory**, not a whole-dir symlink. Repo skills under `ai/skills/` are linked in **per-item** by `scripts/lib/link-skills.sh` (called from `scripts/sync-ai-configs.sh`; Windows does the same in `deploy_windows.ps1`). This leaves room to install public skills with `npx skills add -g <github-repo>` — they land in `~/.claude/skills/<name>` outside the dotfiles repo. Edit your own skills in `ai/skills/`; they're live via the symlink. A public skill that shares a repo skill's name wins (the repo skill is skipped).

### Shell Configuration

Zsh loads via `zshrc_manager.sh` which:

1. Detects IDE terminals (IntelliJ, VSCode, Cursor) and skips tmux attachment
2. Sources `zshrc.sh` for aliases, plugins, and environment setup
3. Auto-attaches to tmux session outside IDEs (macOS/Linux only)

Key aliases: `y` (yazi with cd-on-exit), `cd` (aliased to zoxide `z`), `ls/ll/la/lt` (eza variants).

### Cross-Tool Integration

- **Navigation:** Ctrl+hjkl works across tmux/wezterm panes and vim splits
- **Theme:** Catppuccin Frappe used consistently (wezterm, tmux, yazi, komorebi)
- **Font:** JetBrains Mono Nerd Font
- **Notifications (Windows):** DISABLED 2026-08-12 (minimal Claude setup, see docs/superpowers/specs/2026-08-12-claude-notify-minimal-design.md); machinery kept in place, described below as-built. Clicking a Claude Code desktop toast focuses the exact WezTerm window/workspace/tab/pane that fired it. The `claude-wez://` URL-protocol handler drops a one-shot focus-request file (`~/.cache/claude-notify/wezterm-focus/<mux>/<pane>`, UTC-epoch body, 60s TTL) that `wezterm.lua` consumes on its next status tick and raises natively — `wezterm cli` cannot focus across windows on Windows, so the GUI Lua API is the only reliable path. `deploy_windows.ps1` installs the `BurntToast` module and registers the handler as `wscript.exe → ai/claude/hooks/bin/claude-wez-launch.vbs` (windowless, so clicking never flashes Windows Terminal). Distinct from the tab-badge alert channel (`wezterm-alerts/`).

| Toast-click focus file | Purpose |
|------------------------|---------|
| `ai/claude/hooks/bin/claude-notify.ps1` | Toast emit + `-Activate` URI handler (writes the focus-request file). URI guard: pane `^\d+$`, mux `^[A-Za-z0-9_-]+$` (blocks path traversal). |
| `ai/claude/hooks/bin/claude-wez-launch.vbs` | Windowless launcher (`wscript` → hidden pwsh; avoids a terminal flash) |
| `.config/wezterm/wezterm_claude_focus.lua` | Pure focus module (`dir`/`mux_tag`/`pending` helpers, unit-tested) |
| `.config/wezterm/wezterm.lua` | Focus consumption (status-tick poll → `set_active_workspace`/`activate`/`focus`) |

## Vault RAG-lite (Obsidian wiki recall)

Two hooks ground every session in Max's Obsidian vault (per-machine path resolved by `ai/claude/hooks/lib/obsidian-vault.sh`; override with `$OBSIDIAN_VAULT`). Expected absence (no vault/index on a machine) is silent; if the vault resolves but injection breaks, `vault-map.sh` injects a ⚠ warning — never silence.

| Purpose | Path |
|---------|------|
| SessionStart **slim map** — derives a titles-only catalog from `05.Wiki/index.md` (Maps hubs keep summaries; ~3K tokens) and injects it. Content streams through `jq -Rs`, never argv (a 101KB index once blew the ~32KB MSYS limit silently). **Temporarily disabled** (commit 12c49a8 — its `~/.claude` symlink dangled after the `claude/` → `ai/` move and errored every session start); run `/vault-map` to inject the map on demand until it's re-wired. | `ai/claude/hooks/vault-map.sh` |
| UserPromptSubmit **recall** — on recall-shaped prompts ("what did I…", "I/we tried/built/set up…"), ripgrep-searches the vault and injects ranked note titles as leads (title matches outrank body matches; sensitive-looking files excluded). | `ai/claude/hooks/vault-recall.sh` |

Tests: `ai/claude/hooks/tests/test-vault-{map,recall}.sh`; run all with `bash ai/claude/hooks/tests/run-tests.sh`.

Capture is manual: `/wiki-capture` (`ai/claude/commands/wiki-capture.md`) files durable knowledge from a session into `05.Wiki/`. (The automated Session Memory Protocol — `/close`, session ledger, continuity read-back — was retired 2026-07-02; see git history if resurrecting.)

## Code Style

`.editorconfig` is authoritative (insert final newline, LF line endings everywhere). Key rules:

- **Lua** (Neovim/Wezterm): 4-space indent, ≤120 cols, `snake_case`, stylua-compatible. LuaLS annotations (`---@param`) on complex functions; `pcall()` in critical paths. Layout: `init.lua` bootstraps, `lua/config/` core (options/keymaps/autocmds), `lua/plugins/` one file per plugin group.
- **Shell** (bash/zsh): 2-space indent, quote every expansion (`"$var"`), guard with `[ -x "$(command -v prog)" ]` / `[ -f "$file" ]`, `set -e` for fail-fast.
- **PowerShell**: 2-space indent, comment-based help header, typed/`[switch]` params, `try/catch`, `#Requires -RunAsAdministrator` (or manual check) where needed.
- **JSON/TOML**: 2-space indent; follow the TOML spec strictly.

No `.cursorrules` or `.github/copilot-instructions.md` exist — this file is the single guide.

## Important Patterns

**Platform detection (Lua):**

```lua
if vim.fn.has("win32") == 1 then       -- Windows
elseif vim.fn.has("mac") == 1 then     -- macOS
else                                    -- Linux
end
```

**VSCode keymaps (OCP):** configuration-driven editor-variant detection (Cursor, Antigravity, VSCode) with automatic fallback to VSCode defaults. When adding commands or variants, follow `docs/VSCODE_KEYMAPS_OCP_REFACTORING.md`.

## Key Paths

| Tool / purpose | Path |
|----------------|------|
| Neovim | `.config/nvim/` (`init.lua` bootstraps LazyVim; plugins in `lua/plugins/`) |
| Wezterm | `.config/wezterm/wezterm.lua` |
| Tmux (macOS/Linux) | `tmux/tmux.conf` |
| Zsh | `zsh/zshrc.sh` (main) + `zsh/zshrc_manager.sh` (entry point) |
| Starship | `.config/starship.toml` |
| Yazi / Lazygit | `.config/yazi/`, `.config/lazygit/config.yml` |
| Komorebi (Windows) | `.config/komorebi/komorebi.json` |
| YASB (Windows status bar) | `.config/yasb/config.yaml` + `styles.css` (reload: `yasbc reload`) · `.config/yasb/yasb-toggle.ps1` (bar+offset toggle: `Hyper+B` / pwsh `bar`) |
| Kanata (Windows) | `.config/kanata/kanata.win.kbd` (config) · `.config/kanata/kanata-toggle.ps1` (start/stop/`-State`/`-Off`) |
| Yabai (macOS) | `.config/yabai/yabairc`; signal/helper scripts `.config/yabai/scripts/` |
| SketchyBar (macOS) | `.config/sketchybar/` (`sketchybarrc` + `plugins/`) · `bar-toggle.sh` (bar + yabai offset toggle: `Hyper+B B`) |
| Hammerspoon (macOS) | `.config/hammerspoon/` (→ `~/.hammerspoon`) |
| stackline (macOS) | `.config/hammerspoon/stackline/` (vendored `poddarh` fork) + `stackline_config.lua` (Frappe overrides); notes `docs/superpowers/stackline-fork-notes.md` |
| Kanata (macOS) | `.config/kanata/kanata.kbd` (+ `dev.kanata.kanata.plist`) · `.config/kanata/kanata-flip.sh` (WORK/GAME flip: bar pill click or `Hyper+G`) |
| Profile toggle (Windows) | `.config/profile/profile-toggle.ps1` (engine; `game`/`ungame`/`work` in pwsh) · `.config/profile/profile-elevated.ps1` (elevated task body) |
| textfix (Windows) | `.config/textfix/textfix.ps1` (engine + `textfix.Tests.ps1` Pester) · `.config/textfix/textfix.ahk` (Hyper+E) |
| BF6 settings (Windows) | `.config/bf6/user.cfg` (symlinked cvars) - `.config/bf6/bf6-settings.ps1` (`-Verify` to audit, no args to patch PROFSAVE; refuses while bf6.exe runs) |
| Zed | `zed/settings.unix.json` (mac/Linux), `zed/settings.windows.json` (Windows), `zed/keymap.json` |
| IdeaVim | `.ideavimrc` |
| PowerShell | `.config/powershell/Microsoft.PowerShell_profile.ps1` |
| Claude Code | `ai/claude/` → `~/.claude/` |
| Ad-hoc MCP configs | `ai/claude/mcp/<name>.json` — rare-use servers (e.g. figma), launched per-session via the pwsh `ccmcp <name> [<name>…]` function (`claude --mcp-config`) |
| Tool updater (mac/Linux) | `scripts/update-tools.sh` — pulls the latest upstream release binaries into `~/.local/bin` (ahead of `/usr/bin` and `/usr/local/bin` in PATH, so no sudo and no fighting dpkg), then updates fzf, oh-my-zsh, tmux and Neovim plugins. apt pins these years back (ripgrep 14 vs 15, eza 0.18 vs 0.23), so Linux takes GitHub releases; macOS defers to `brew upgrade` scoped to just these formulae. Add a tool by appending one row to its `TOOLS` table. |
| Claude skills linker (mac/Linux) | `scripts/lib/link-skills.sh` (called by `scripts/sync-ai-configs.sh`) |
| Global agent instructions | `ai/AGENTS.md` (distinct from this repo-root file) → `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md`, `~/.pi/agent/AGENTS.md`, `~/.copilot/copilot-instructions.md` (Cursor: `scripts/copy-agents-rules.sh`, or `Copy-AgentsRules`/`ccrules` on Windows). Verify with `bash scripts/sync-ai-configs.sh --check` |
| opencode | `.config/opencode/opencode.jsonc` |
| Winget install manifests | `packages/winget-{core,dev,gamedev,comfort,optional}.json` (imported by `deploy_windows.ps1` via `-Manifests`/`-IncludeOptional`) |
| Secrets (gitignored) | `~/.config/dotfiles/secrets.env` (template: `secrets.env.example`) |
