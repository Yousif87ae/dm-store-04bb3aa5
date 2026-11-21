#!/bin/bash
# الفحص الذاتي للمشروع — يُشغَّل بعد كل تعديل وقبل كل تسليم. يفشل إن تراجع رقمٌ أو عاد عيبٌ أُصلح.
# كل بند: chk "<وصف>" <شرط>  ⟵ أضِف بنداً مع كل إصلاح. لا يُحذف بند ولا تُخفَّض عتبة إلا بسبب مكتوب في LESSONS.md
fail=0; chk(){ d=$1; shift; if "$@" >/dev/null 2>&1; then echo "  ✓ $d"; else echo "  ✗ $d"; fail=1; fi; }
cd "$(dirname "$0")/.."
# كل سكربت يُفحص بمفسِّر سطره الأول (zsh لسكربتات zsh) — درس 21-11: فحص bash لسكربت zsh إنذار كاذب
syn(){ case "$(head -1 "$1")" in *zsh*) zsh -n "$1";; *) bash -n "$1";; esac; }; export -f syn
chk "صياغة كل سكربتات الصدفة سليمة" bash -c 'git ls-files "*.sh" | while IFS= read -r f; do syn "$f" || exit 1; done'
chk "LESSONS.md موجود" test -s guards/LESSONS.md
# chk "مثال: الرقم المثبَّت ≥ 82" bash -c '[ "$(./measure.sh)" -ge 82 ]'
[ $fail = 0 ] && echo "النتيجة: نجح" || echo "النتيجة: فشل"; exit $fail
