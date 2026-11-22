#!/bin/bash
# lintguards.sh [مجلد=.] — فحصٌ ساكن لسكربتات الصدفة يلتقط أخطاءً وقعت فعلاً. يخرج 1 إن وُجد خرق.
#  ق١ تضمين الحارس بمسارٍ نسبيّ إلى $0 ينكسر بعد إعادة التشغيل من النسخة المؤقتة ⟵ يجب أن يكون مطلقاً ($HOME أو مساراً كاملاً).
#  ق٢ سكربت يبدأ عملاً في الخلفية أو حلقة انتظار طويلة بلا حارس النسخ الذاتي.
#  النطاق: إن وُجد guards/lint.scope (مجلد في كل سطر) فُحصت تلك المجلدات فقط (الأرشيف المجمَّد لا يُفحص). ق٢ تنبيه لا يُفشل.
#  ق٣ تضمين مكتبةٍ مدرجة في guards/clobber.list (مكتبات تعيد تعريف متغيّرات عامة) ⟵ استعمل بديلها المكتوب بجانبها.
D=${1:-.}; bad=0; L="$D/guards/clobber.list"
while IFS= read -r f; do
  if grep -nE '^\. .*dirname "\$0".*selfcopy' "$f" >/dev/null; then echo "ق١ $f: تضمين selfcopy بمسار نسبيّ إلى \$0"; bad=1; fi
  if grep -qE 'until .*sleep [0-9]{2,}|while .*sleep [0-9]{2,}' "$f" && ! grep -qE 'selfcopy|_SELFCOPY' "$f"; then echo "ق٢ (تنبيه) $f: حلقة انتظار طويلة بلا حارس النسخ الذاتي"; fi
  if [ -s "$L" ]; then while IFS='|' read -r pat alt; do [ -z "$pat" ] && continue
      if grep -nE "^[[:space:]]*(\.|source) .*$pat" "$f" >/dev/null; then echo "ق٣ $f: يضمّن $pat ⟵ استعمل $alt"; bad=1; fi; done < "$L"; fi
done < <( { if [ -s "$D/guards/lint.scope" ]; then while IFS= read -r d; do [ -n "$d" ] && find "$D/$d" -name '*.sh' 2>/dev/null; done < "$D/guards/lint.scope"; else find "$D" -name '*.sh' -not -path '*/.git/*' -not -path '*/guards-kit/*' -not -path '*/node_modules/*' -not -path '*/.build*/*' 2>/dev/null; fi; } )
[ $bad = 0 ] && echo "lintguards: سليم"; exit $bad
