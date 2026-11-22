#!/bin/bash
# watchdog — حارسٌ حيّ لعملٍ طويل: كل 5 دقائق يفحص الطاقة · حياة العملية · سرعة التقدّم · المزاحمة، ويسجّل وينبّه (إشعار النظام) عند الخلل.
# دروس 22-11: نفاد البطارية أوقف التدريب 3 ساعات · مزاحمة أبطأته 17 مرة — ولم يظهر أيٌّ منهما في سجل. انسخه وعدّل الأسطر الثلاثة التالية.
. "$HOME/foiz-build/guards/selfcopy.inc.sh" 2>/dev/null
PROC_PAT=${PROC_PAT:?نمط العملية}      # مثال: 'lineeye train'
PROGRESS_CMD=${PROGRESS_CMD:?أمر يطبع رقم التقدّم}   # مثال: tail -1 run/train-log.tsv | cut -f1
LOG=${LOG:?ملف السجل}; MINRATE=${MINRATE:-0.5}; K="$(dirname "${GUARD_ORIG:-$0}")"; G=${GUARDS_KIT:-$HOME/foiz-build/guards-kit}
say(){ echo "$(date '+%m-%d %H:%M:%S') حارس: $1" >> "$LOG"; osascript -e "display notification \"$1\" with title \"حارس المشروع\"" >/dev/null 2>&1; }
prev=$(eval "$PROGRESS_CMD" 2>/dev/null); slow=0; lowb=0
while pgrep -f "$PROC_PAT" >/dev/null; do sleep 300
  b=$(pmset -g batt); pct=$(echo "$b" | grep -o '[0-9]*%' | head -1 | tr -d '%')
  if [ -n "$pct" ] && ! echo "$b" | head -1 | grep -q 'AC Power' && [ "$pct" -lt 40 ]; then lowb=$((lowb+1)); [ $((lowb % 3)) = 1 ] && say "على البطارية ${pct}٪ والعمل الطويل جارٍ — صِل الشاحن"; else lowb=0; fi
  now=$(eval "$PROGRESS_CMD" 2>/dev/null); rate=$(awk -v a="${prev:-0}" -v b="${now:-0}" 'BEGIN{printf "%.2f",(b-a)/300}')
  if awk -v r="$rate" -v m="$MINRATE" 'BEGIN{exit !(r<m)}'; then slow=$((slow+1)); [ $slow = 2 ] && say "التقدّم بطيء ($rate/ث < $MINRATE) — $(bash $G/contend.sh 60 "$PROC_PAT" | tail -n +2 | tr '\n' ' ' | cut -c1-120)"; else slow=0; fi
  prev=$now; done
say "العملية ($PROC_PAT) توقفت عند ${prev:-؟}"
