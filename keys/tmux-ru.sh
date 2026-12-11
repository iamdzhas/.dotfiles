#!/usr/bin/env bash
# Run by .tmux.conf after all bindings and plugins are loaded. Using keys.conf:
#  - gives every single-key Latin binding in the prefix and copy-mode-vi tables
#    a twin on the Cyrillic key in the same physical position;
#  - in the root table, turns Cyrillic keys into Latin ones while a TRANSLATE_APPS
#    program runs in the active pane, and passes them through unchanged elsewhere.
set -euo pipefail
export LC_ALL=C.UTF-8 # character-wise string indexing for Cyrillic

CONF="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/keys.conf"

conf() { sed -n "s/^$1=//p" "$CONF" | tail -1; }
LATIN="$(conf LATIN)"
CYRILLIC="$(conf CYRILLIC)"
APPS="$(conf TRANSLATE_APPS)"

if [ "${#LATIN}" -ne "${#CYRILLIC}" ]; then
  tmux display-message "keys.conf: LATIN and CYRILLIC differ in length, Cyrillic twins skipped"
  exit 0
fi

declare -A twin
for ((i = 0; i < ${#LATIN}; i++)); do
  twin["${LATIN:i:1}"]="${CYRILLIC:i:1}"
done

OUT="$(mktemp)"
trap 'rm -f "$OUT"' EXIT

# list-keys prints bindings in config syntax: copy each line with the key swapped.
re='^(bind-key +(-r +)?-T +[^ ]+ +)([^ ]+)( +.*)$'
for table in prefix copy-mode-vi; do
  while IFS= read -r line; do
    [[ $line =~ $re ]] || continue
    key="${BASH_REMATCH[3]}"
    [[ ${#key} -eq 2 && $key == \\* ]] && key="${key:1}" # \; \" \' \{ \} \~
    [[ ${#key} -eq 1 && -n ${twin[$key]+x} ]] || continue
    printf '%s%s%s\n' "${BASH_REMATCH[1]}" "${twin[$key]}" "${BASH_REMATCH[4]}" >>"$OUT"
  done < <(tmux list-keys -T "$table")
done

if [ -n "$APPS" ]; then
  cond="#{m/r:^(${APPS// /|})\$,#{pane_current_command}}"
  for ((i = 0; i < ${#LATIN}; i++)); do
    hex="$(printf '%x' "'${LATIN:i:1}")"
    printf "bind-key -n %s if-shell -F '%s' 'send-keys -H %s' 'send-keys -l %s'\n" \
      "${CYRILLIC:i:1}" "$cond" "$hex" "${CYRILLIC:i:1}" >>"$OUT"
  done
else
  # Remove translations left by an earlier load with a non-empty list.
  for ((i = 0; i < ${#CYRILLIC}; i++)); do
    printf 'unbind-key -q -n %s\n' "${CYRILLIC:i:1}" >>"$OUT"
  done
fi

tmux source-file "$OUT"
