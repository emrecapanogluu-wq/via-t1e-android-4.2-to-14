#!/bin/bash
# Full benchmark set once the tablet is calm; nothing else may run meanwhile. Usage: tur25.sh <label>
cd .
for i in $(seq 60); do l=$(adb shell 'cut -d" " -f1 /proc/loadavg' | tr -d '\r'); [ "${l%.*}" -lt 3 ] && break; sleep 5; done; echo "load $l"
for part in akis akis akis liste acilis sistem coklu; do
  for t in 1 2; do
    adb wait-for-device; o=$(bash kiyas.sh $1 $part 2>&1); echo "$o"
    echo "$o" | grep -qE "not found|offline|no devices" || break
    printf '# %s %s bu tur GECERSIZ: USB koptu\n' "$1" "$part" >> kiyas.tsv
  done
done; echo TAMAM
