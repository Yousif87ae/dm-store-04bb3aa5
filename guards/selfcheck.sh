#!/bin/bash
# الفحص الذاتي للمشروع — يُشغَّل بعد كل تعديل وقبل كل تسليم. يفشل إن تراجع رقمٌ أو عاد عيبٌ أُصلح.
# كل بند: chk "<وصف>" <شرط>  ⟵ أضِف بنداً مع كل إصلاح. لا يُحذف بند ولا تُخفَّض عتبة إلا بسبب مكتوب في LESSONS.md
fail=0; chk(){ d=$1; shift; if "$@" >/dev/null 2>&1; then echo "  ✓ $d"; else echo "  ✗ $d"; fail=1; fi; }
cd "$(dirname "$0")/.."
chk "صياغة كل سكربتات الصدفة سليمة" bash -c 'for f in $(git ls-files "*.sh"); do bash -n "$f" || exit 1; done'
chk "LESSONS.md موجود" test -s guards/LESSONS.md
# chk "مثال: الرقم المثبَّت ≥ 82" bash -c '[ "$(./measure.sh)" -ge 82 ]'
[ $fail = 0 ] && echo "النتيجة: نجح" || echo "النتيجة: فشل"; exit $fail
