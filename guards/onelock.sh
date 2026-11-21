#!/bin/bash
# onelock.sh <اسم المورد> <الأمر…> — عمليةٌ واحدة على المورد في المرة. قفلٌ بمجلّد (ذرّي) يحمل رقم العملية؛ القفل اليتيم يُزال.
N=$1; shift; L="${GUARD_LOCKDIR:-/tmp}/guard.$N.lock"
if ! mkdir "$L" 2>/dev/null; then p=$(cat "$L/pid" 2>/dev/null)
  if [ -n "$p" ] && kill -0 "$p" 2>/dev/null; then echo "$(date '+%F %T') رُفض «$*»: المورد $N مشغول بالعملية $p" | tee -a "${GUARD_LOG:-/tmp/guard.log}" >&2; exit 75; fi
  rm -rf "$L"; mkdir "$L" || exit 75; fi
echo $$ > "$L/pid"; trap 'rm -rf "$L"' EXIT INT TERM
"$@"
