[[ -n "$REX_BLOCK" ]] || return 0

typeset -g __rex_last_label=""

__rex_report_status() {
  local git_info git_email label aws_profile="${AWS_PROFILE:-$AWS_DEFAULT_PROFILE}"
  local -a segments
  git_info=("${(@f)$(git rev-parse --path-format=absolute --git-common-dir --abbrev-ref HEAD 2>/dev/null)}")
  if (( ${#git_info} == 2 )); then
    segments+=("${git_info[1]:h:t}:${git_info[2]}")
    git_email="$(git config user.email 2>/dev/null)"
    [[ -n "$git_email" ]] && segments+=("$git_email")
  fi
  if [[ -n "$aws_profile" ]]; then
    segments+=("aws:$aws_profile")
  fi
  label="${(j: · :)segments}"
  label="${label:-shell}"
  [[ "$label" == "$__rex_last_label" ]] && return
  __rex_last_label="$label"
  rex block rename "$REX_BLOCK" "$label" >/dev/null 2>&1 &!
}

__rex_show_hints() {
  zle -M $'⌥←→ word · ⌘←→ line · ⌘⇧←→ move tab · ⌘1-9 go tab\n⌃⇧arrows go split · ⌘D split ⇆ · ⌘⇧D split ⇅ · ⌘W close'
}

typeset -gA __rex_startup_sessions=(
  notes "$HOME/Documents/notes"
  dotfiles "$HOME/Projects/dotfiles"
)

__rex_ensure_sessions() {
  local -a existing
  local label
  existing=("${(@f)$(rex ls --json 2>/dev/null | jq -r '.sessions[].label')}")
  for label in "${(@k)__rex_startup_sessions}"; do
    (( ${existing[(Ie)$label]} )) && continue
    rex new "$label" -c "$__rex_startup_sessions[$label]" >/dev/null 2>&1
  done
}

__rex_ensure_sessions &!

autoload -Uz add-zsh-hook add-zle-hook-widget
add-zsh-hook precmd __rex_report_status
add-zle-hook-widget line-init __rex_show_hints
