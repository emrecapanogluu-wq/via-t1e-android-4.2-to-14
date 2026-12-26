#!/bin/bash
# kullanim: kb.sh <kaynak> <cikti> <defconfig>
export PATH=~/tc/bin:$PATH; cd $1; M="make -s O=$2 ARCH=i386 CROSS_COMPILE=x86_64-linux-android- HOSTCFLAGS=-fcommon"
s=$(date +%s); $M $3 && $M -k -j8 bzImage modules; echo "SONUC=$? sure=$(( $(date +%s)-s ))s"
