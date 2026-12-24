#!/bin/bash
# Every test of the addon, side by side, under the rules of the game's older Lua (strict.lua).
# usage, from the repository's folder: bash tests/run.sh [part of-how-many]     for instance: bash tests/run.sh 1 4
# LUA: the Lua 5.4 to take ("lua5.4" or "lua" where nothing is said); OUT: a folder for all they print.
cd "$(dirname "$0")/.." || exit 1
PART=${1:-1}; OF=${2:-1}
LUA=${LUA:-$(command -v lua5.4 || command -v lua)}
[ -n "$LUA" ] || { echo "Lua 5.4 was not found. Install it, or say where it is: LUA=/path/to/lua bash tests/run.sh"; exit 1; }
OUT=${OUT:-$(mktemp -d)}; mkdir -p "$OUT"

# The longest first; they are dealt out to the parts so that each has about as much to do.
JOBS=("log" "macros" "keys" "groups" "macros:- pve" "gear" "pve" "seekers" "mates" "wins" "evenings:25 1" "stage" "evenings:25 26"
    "evenings:25 51" "evenings:25 76" "join" "evenings:25 101" "evenings:25 126" "evenings:25 151" "window" "people" "evenings:25 176"
    "evenings:25 201" "evenings:25 226" "clubs" "evenings:25 251" "evenings:25 276" "fields" "fellows" "feats" "minimal" "pages"
    "switches:- 1" "switches:- 2" "trials" "after" "news" "rise" "switches:- 3" "fights" "runs" "wild" "members")
mine=(); for i in "${!JOBS[@]}"; do
    p=$((i % (2 * OF))); [ $p -ge "$OF" ] && p=$((2 * OF - 1 - p))
    [ $((p + 1)) -eq "$PART" ] && mine+=("${JOBS[$i]}")
done
# None in the folder may be forgotten here.
for f in tests/*_test.lua; do
    name=$(basename "$f" _test.lua)
    printf '%s\n' "${JOBS[@]%%:*}" | grep -qx "$name" || { echo "tests/run.sh does not know $f: add it to JOBS"; exit 1; }
done

name() { echo "$1" | tr -c 'a-z0-9\n' '_'; }
for job in "${mine[@]}"; do
    # shellcheck disable=SC2086
    "$LUA" tests/strict.lua "tests/${job%%:*}_test.lua" KinetixPVPForever $([[ $job == *:* ]] && echo "${job#*:}") \
        < /dev/null > "$OUT/$(name "$job").txt" 2>&1 &
done
wait
bad=0
for job in "${mine[@]}"; do
    its="$OUT/$(name "$job").txt"
    if tail -1 "$its" | grep -q ': ok (' && ! grep -q '^5\.1: ' "$its"; then
        tail -1 "$its"
    else
        bad=$((bad + 1)); echo "== ${job%%:*}: something is wrong"; grep -v '^left out: ' "$its" | head -60 | cut -c1-600
    fi
done
[ $bad -eq 0 ] && echo "All ${#mine[@]} went well." || { echo "$bad of ${#mine[@]} found something."; exit 1; }
