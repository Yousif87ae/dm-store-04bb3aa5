# يُضمَّن في أول السكربت:  . "$(dirname "$0")/guards/selfcopy.inc.sh"
# السكربت يعيد تشغيل نفسه من نسخةٍ مؤقتة، فتعديلُ الملف الأصلي أثناء التشغيل لا يمسّ ما يجري.
if [ -z "${GUARD_SELFCOPY:-}" ]; then _g=$(mktemp /tmp/guard_run.XXXXXX); cp "$0" "$_g"; GUARD_SELFCOPY=1 GUARD_ORIG="$0" exec bash "$_g" "$@"; fi
unset GUARD_SELFCOPY
