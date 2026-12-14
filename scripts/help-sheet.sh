# Keyboard-shortcut cheatsheets, styled after Omarchy's keybindings menu.
#
# The look is one printf: the chord padded to exactly COLUMN characters, then a
# literal arrow, then the description. Every row pads identically, so the arrows
# form a vertical rule down the middle - that alignment IS the look.
#
# rofi is layer-shell, so it self-centres and takes keyboard focus with no
# Hyprland window rule. Do not add one; it would do nothing.

set -euo pipefail

COLUMN=35
RUNDIR="${XDG_RUNTIME_DIR:-/tmp}"
STATE="$RUNDIR/help-sheet.current"   # which sheet is showing (read by ALT+Tab)
NEXT="$RUNDIR/help-sheet.next"       # ALT+Tab writes the sheet to switch to
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/help-sheet"

# ---------------------------------------------------------------------------
# Formatting
# ---------------------------------------------------------------------------

fmt() { awk -F'\t' -v c="$COLUMN" '$1 != "" { printf "%-*s \xe2\x86\x92 %s\n", c, $1, $2 }'; }

# ---------------------------------------------------------------------------
# Hyprland - from `hyprctl binds`, reading the bindd description field.
# Falls back to dispatcher+arg so an un-migrated bind still shows something.
# ---------------------------------------------------------------------------

render_hypr() {
  hyprctl binds -j \
    | jq -r '.[] | [ (.modmask|tostring), .key,
                     (if (.description // "") != "" then .description
                      else ((.dispatcher // "") + " " + (.arg // "")) end) ] | @tsv' \
    | awk -F'\t' '
        BEGIN {
          m[0]=""; m[1]="SHIFT"; m[4]="CTRL"; m[5]="SHIFT CTRL"; m[8]="ALT"
          m[9]="SHIFT ALT"; m[12]="CTRL ALT"; m[64]="SUPER"; m[65]="SUPER SHIFT"
          m[68]="SUPER CTRL"; m[72]="SUPER ALT"; m[76]="SUPER CTRL ALT"
        }
        {
          mod = ($1 in m) ? m[$1] : ("MOD" $1)
          chord = (mod == "") ? $2 : (mod " + " $2)
          gsub(/[ \t]+$/, "", $3)
          if ($3 != "") printf "%s\t%s\n", chord, $3
        }' \
    | sort -u | fmt
}

# ---------------------------------------------------------------------------
# tmux - diff a throwaway server against a bare one, so only YOUR bindings and
# your plugins' bindings show, not tmux's ~260 defaults. The plugin bindings
# (copycat, sessionist, resurrect) exist nowhere in home.nix and are the ones
# most worth a cheatsheet.
#
# -L uses a private socket and the server exits by itself once the command
# returns; it never touches a running session.
# ---------------------------------------------------------------------------

render_tmux() {
  conf="$HOME/.config/tmux/tmux.conf"
  defaults=$(tmux -f /dev/null -L helpsheet-bare list-keys 2>/dev/null | sed 's/  */ /g' | sort || true)
  if tmux has-session 2>/dev/null; then
    current=$(tmux list-keys 2>/dev/null | sed 's/  */ /g' | sort || true)
  else
    current=$(tmux -f "$conf" -L helpsheet list-keys 2>/dev/null | sed 's/  */ /g' | sort || true)
  fi

  comm -13 <(printf '%s\n' "$defaults") <(printf '%s\n' "$current") \
    | sed -E 's#/nix/store/[a-z0-9]+-tmuxplugin-([a-zA-Z0-9-]+)-[^/]*/[^ "]*#[\1]#g' \
    | awk '
        {
          table = ""; key = ""; cmd = ""
          for (i = 1; i <= NF; i++) {
            if ($i == "-T") { table = $(i+1); key = $(i+2)
                              for (j = i+3; j <= NF; j++) cmd = cmd (cmd=="" ? "" : " ") $j
                              break }
          }
          if (key == "") next
          if      (table == "prefix")       pfx = "PREFIX + "
          else if (table == "root")         pfx = ""
          else if (table ~ /^copy-mode/)    pfx = "COPY + "
          else                              pfx = table " + "
          # The rows are for recognising a binding, not reading its source.
          if (length(cmd) > 58) cmd = substr(cmd, 1, 55) "..."
          printf "%s%s\t%s\n", pfx, key, cmd
        }' \
    | sort -u | fmt
}

# ---------------------------------------------------------------------------
# Neovim - read from the config itself, headless, so the sheet cannot drift:
# a keymap is on the sheet when it has a `desc`. Give a new one a desc and it
# shows up; the config's own maps all have one.
#
#   - Every mode: a row says which modes when it is not plain normal mode.
#   - Buffer-local maps are absent from nvim_get_keymap. The LSP ones come
#     from running the LspAttach handlers on a scratch buffer, and diffview's
#     in-view keys from its lazy spec (diff-vim.lua) - both the real config.
#   - Keys that exist only inside a special buffer, set by code the dump cannot
#     run headless, are listed by hand below: completion, the vault panel and
#     the rhythm note app (rhythm.lua). Keep those in step with their source.
#   - <leader> is space, which nvim reports as a literal space.
# Cached because loading the lazy plugins headless costs a couple of seconds.
# ---------------------------------------------------------------------------

nvim_dump() {
  # TSV on stderr: nvim's stdout is the (headless) screen.
  nvim --headless -c 'lua
      local modes = { "n", "x", "o", "i", "c", "t" }
      local label = { x = "visual", o = "operator", i = "insert", c = "command", t = "terminal" }
      local rows, seen = {}, {}
      local function add(lhs, desc, mode, ctx)
        if not desc or desc == "" or lhs:find("<Plug>", 1, true) or lhs:find("<SNR>", 1, true) then return end
        -- nvim defaults that only restate stock Vim say ":help ..."; not shortcuts of this config.
        if desc:find("^:help ") then return end
        if vim.g.mapleader == " " then lhs = lhs:gsub("<[Ss]pace>", " "):gsub(" ", "<leader>") end
        lhs = lhs:gsub("Bslash", "\\")
        desc = desc:gsub("%s+", " ")
        if ctx and desc:sub(1, #ctx):lower() ~= ctx:lower() then desc = ctx .. ": " .. desc end
        local k = lhs .. "\t" .. desc
        if not seen[k] then seen[k] = {}; rows[#rows + 1] = k end
        seen[k][mode] = true
      end
      local function add_maps(list, mode, ctx)
        for _, m in ipairs(list) do add(m.lhs, m.desc, mode, ctx) end
      end

      for _, mode in ipairs(modes) do add_maps(vim.api.nvim_get_keymap(mode), mode) end

      -- LSP: the handlers only need a buffer; any that want a live client fail
      -- harmlessly under pcall.
      local buf = vim.api.nvim_create_buf(false, true)
      for _, au in ipairs(vim.api.nvim_get_autocmds({ event = "LspAttach" })) do
        if type(au.callback) == "function" then
          pcall(au.callback, { buf = buf, event = "LspAttach", data = { client_id = -1 } })
        end
      end
      for _, mode in ipairs(modes) do add_maps(vim.api.nvim_buf_get_keymap(buf, mode), mode, "LSP") end

      -- diffview: entries are { mode, lhs, rhs, { desc = ... } }.
      local ok, lazy = pcall(require, "lazy.core.config")
      local dv = ok and lazy.plugins["diffview.nvim"]
      local km = dv and type(dv.opts) == "table" and dv.opts.keymaps or {}
      for panel, maps in pairs(km) do
        for _, e in ipairs(maps) do
          for _, mode in ipairs(type(e[1]) == "table" and e[1] or { e[1] }) do
            add(e[2], e[4] and e[4].desc, mode, "diffview " .. panel:gsub("_", " "))
          end
        end
      end

      for _, k in ipairs(rows) do
        local ms = {}
        for _, mode in ipairs(modes) do
          if seen[k][mode] and mode ~= "n" then ms[#ms + 1] = label[mode] end
        end
        if #ms > 0 then
          k = k .. " (" .. (seen[k].n and "normal, " or "") .. table.concat(ms, ", ") .. ")"
        end
        io.stderr:write(k, "\n")
      end' \
    -c 'qa' 2>&1 >/dev/null | awk -F'\t' 'NF >= 2 && $1 != ""' || true

  # Completion menu (nvim-cmp, completions.lua): insert mode, while it is open.
  printf '<C-Space>\tCompletion: open the menu (insert)\n'
  printf '<C-n> / <C-p>\tCompletion: next / previous item (insert)\n'
  printf '<CR>\tCompletion: accept the item (insert)\n'
  printf '<C-e>\tCompletion: close the menu (insert)\n'
  printf '<C-b> / <C-f>\tCompletion: scroll the docs (insert)\n'

  # Vault panel (vault_panel.lua, <leader>ov): inside the panel.
  printf 'q\tVault panel: close it\n'

  # rhythm note app (SUPER+N, rhythm.lua) - its own nvim. App-wide:
  printf 'ALT + Tab\trhythm: next view (any mode)\n'
  printf 'ALT + SHIFT + Tab\trhythm: previous view (any mode)\n'
  printf 'ALT + C\trhythm: new note for today (any mode)\n'
  printf '<leader>tt\trhythm: vault tree (in the note app)\n'
  # ...and on its board and radar views:
  printf 'j / k  (or Down / Up)\trhythm board: move between rows\n'
  printf 'h / l  (or Left / Right)\trhythm board: move between columns\n'
  printf 'gg / G\trhythm board: first / last row\n'
  printf '<CR>\trhythm board: jump to the selected item\n'
  printf 'x\trhythm board: drop the selected item\n'
  printf 'd\trhythm board: cut the selected card (d again puts it back)\n'
  printf 'p\trhythm board: paste the cut card into this column\n'
  printf 'r\trhythm board: refresh\n'
  printf 'q\trhythm: next view (radar window: hide it)\n'
}

render_nvim() {
  # The init.lua and lua/ store paths, plus this script's own: home-manager
  # links init.lua and lua/ separately, so an edit to a keymap under lua/
  # never changes init.lua's path - keyed on that alone, the sheet went stale.
  key=$(readlink -f "$HOME/.config/nvim/init.lua" "$HOME/.config/nvim/lua" "$0" 2>/dev/null | tr '\n' ' ')
  cache="$CACHE/nvim.txt"
  if [ -f "$cache" ] && [ "$(head -n1 "$cache")" = "# $key" ]; then
    tail -n +2 "$cache"
    return
  fi
  mkdir -p "$CACHE"
  { printf '# %s\n' "$key"
    nvim_dump | sort -u | fmt
  } > "$cache"
  tail -n +2 "$cache"
}

# ---------------------------------------------------------------------------
# Ghostty - `ghostty +list-keybinds` prints the LIVE set: its own defaults plus
# anything from ~/.config/ghostty/config, which home-manager writes. So this
# sheet needs no curation and cannot drift from the config.
#
# Each line is `keybind = <chord>=<action>`. The chord can itself contain an
# '=' - `ctrl+=` is zoom-in - so the split is at the LAST '=', never the first.
# No action contains one, which is what makes that unambiguous.
# ---------------------------------------------------------------------------

render_ghostty() {
  ghostty +list-keybinds 2>/dev/null \
    | sed 's/^keybind = //' \
    | awk '
        {
          p = 0
          for (i = length($0); i > 0; i--) if (substr($0, i, 1) == "=") { p = i; break }
          if (p < 2) next                      # no chord, or no action
          n++
          chord[n] = substr($0, 1, p - 1)
          act[n]   = substr($0, p + 1)
          have[chord[n]] = 1
        }
        END {
          for (i = 1; i <= n; i++) {
            # ghostty lists the same binding twice, as the physical key and as
            # its logical name: alt+digit_1 AND alt+1. Drop the alias, but only
            # when its twin is actually present, so a config that binds ONLY
            # the physical form still shows up.
            twin = chord[i]; gsub(/digit_/, "", twin)
            if (twin != chord[i] && have[twin]) continue
            c = chord[i]; a = act[i]
            gsub(/_/, " ", c); gsub(/\+/, " + ", c)
            # `ctrl++` is ctrl plus the literal '+' key: the separator and the
            # key collide into a double space. Collapse, then trim.
            gsub(/  +/, " ", c); sub(/ +$/, "", c)
            # `new_split:right` reads as `new split - right`
            gsub(/_/, " ", a); sub(/:/, " \xc2\xb7 ", a)
            printf "%s\t%s\n", toupper(c), a
          }
        }' \
    | sort -u | fmt
}

render() {
  case "$1" in
    hypr) render_hypr ;;
    nvim) render_nvim ;;
    tmux) render_tmux ;;
    ghostty) render_ghostty ;;
    *) echo "unknown sheet: $1" >&2; exit 1 ;;
  esac
}

# Keep this in step with the same rotation in ai-scratchpad-next (home.nix),
# which is the ALT+Tab path -- a compositor bind that rofi itself ignores,
# so it cannot share this function.
next_sheet() {
  case "$1" in
    hypr) echo nvim ;;
    nvim) echo tmux ;;
    tmux) echo ghostty ;;
    *)    echo hypr ;;
  esac
}

# ---------------------------------------------------------------------------

sheet="hypr"
if [ "${1:-}" = "--print" ] || [ "${1:-}" = "-p" ]; then
  render "${2:-hypr}"
  exit 0
fi
[ $# -gt 0 ] && sheet="$1"

# Toggle: a second press while the popup is up dismisses it.
if pgrep -x rofi >/dev/null 2>&1; then
  pkill -x rofi || true
  rm -f "$STATE" "$NEXT"
  exit 0
fi

trap 'rm -f "$STATE" "$NEXT"' EXIT

while :; do
  printf '%s' "$sheet" > "$STATE"
  rc=0
  render "$sheet" | rofi -dmenu -i \
      -p "$sheet" -theme "$HELP_THEME" \
      -kb-custom-1 Tab -kb-element-next '' \
      >/dev/null || rc=$?

  # 10 = kb-custom-1, i.e. plain Tab reached rofi and it exited cleanly.
  if [ "$rc" = "10" ]; then
    sheet=$(next_sheet "$sheet")
    continue
  fi

  # ALT+Tab is a compositor bind (rofi ignores it), so that path
  # kills rofi and leaves the next sheet here instead.
  if [ -f "$NEXT" ]; then
    sheet=$(cat "$NEXT")
    rm -f "$NEXT"
    continue
  fi
  break
done
