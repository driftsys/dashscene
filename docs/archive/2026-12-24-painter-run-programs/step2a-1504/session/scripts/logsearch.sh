#!/bin/bash
# usage: logsearch.sh <logcat>...; lines of the player's process that could name a shader or pipeline failure
for f in "$@"; do
  pid=$(LC_ALL=C sed -n 's/^ *[0-9.]* *\([0-9]*\) .*\[showcase\] renderer: .*/\1/p' "$f" | head -1)
  p=$(LC_ALL=C awk -v p="$pid" '$2 == p' "$f")
  echo "== $f: player pid $pid, $(wc -l <<<"$p" | tr -d ' ') lines; control: $(grep -c '\[session\] entry ' <<<"$p") entry lines"
  echo "   whole log, Vulkan validation names (VUID, VK_LAYER): $(LC_ALL=C grep -c 'VUID\|VK_LAYER' "$f")"
  LC_ALL=C grep -iE 'shader|pipeline|variant|vk_error|vulkan.*(fail|error)|(compil|link).*(fail|error)|InternalError|not supported|spir-?v| E [A-Za-z]| F [A-Za-z]|keyword' <<<"$p" \
    | sed -E 's/^ *[0-9.]+ +[0-9]+ +[0-9]+ //; s/0x[0-9a-f]+/0x_/g; s/[0-9]{4,}/N/g' | cut -c1-230 | sort | uniq -c | sort -rn | sed 's/^/   /'
done
