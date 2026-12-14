# checkout_dir ENV_VAR CONFIG FALLBACK: prints the checkout a launcher runs from.
# Each tool keeps a per-machine config file, and a launcher reads one key from
# it, "checkout": ~/.config/CONFIG (XDG_CONFIG_HOME respected), or the file ENV_VAR
# names for one run (rhythm's RHYTHM_CONFIG, tmux-radar's TMUX_RADAR_CONFIG).
# No file, no key, a key of the wrong type or broken JSON falls back to FALLBACK.
# A leading ~ is expanded. Needs jq on PATH. See the rhythm repo's config notes.
checkout_dir() {
  local cfg dir=""
  cfg="${!1:-${XDG_CONFIG_HOME:-$HOME/.config}/$2}"
  if [ -r "$cfg" ]; then
    dir="$(jq -r 'if type == "object" and (.checkout | type) == "string" then .checkout else "" end' "$cfg" 2>/dev/null || true)"
  fi
  dir="${dir:-$3}"
  case "$dir" in
    \~) dir="$HOME" ;;
    \~/*) dir="$HOME/${dir#\~/}" ;;
  esac
  printf '%s\n' "$dir"
}
