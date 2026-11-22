#!/bin/bash
# contend.sh [cpu%=60] [استثناء regex] — يكشف مزاحمة المورد قبل قياسٍ أو عملٍ ثقيل: يسرد العمليات الثقيلة الأخرى ويخرج 76 إن وُجدت.
# درس 22-11: تصيير تطبيقٍ آخر + قياساتنا نحن أبطأت التدريب 4–17 مرة دون أن يظهر ذلك في أي سجل.
TH=${1:-60}; EX=${2:-^$}; out=$(ps -axo pcpu=,pid=,comm= | awk -v t="$TH" '$1+0>=t' | grep -Ev 'WindowServer|kernel_task|mds|contend' | grep -Ev "$EX")
[ -z "$out" ] && { echo "contend: لا مزاحم (≥ ${TH}٪)"; exit 0; }
echo "contend: عمليات ثقيلة تعمل الآن:"; echo "$out" | awk '{n=split($3,a,"/"); printf "  %s٪  pid %s  %s\n",$1,$2,a[n]}'; exit 76
