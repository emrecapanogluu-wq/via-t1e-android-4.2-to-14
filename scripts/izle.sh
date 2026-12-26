#!/bin/bash
# Print one line per distinct crash (deduplicated for 60 s). Reads logcat text on stdin.
grep -aE --line-buffered "Fatal signal|FATAL EXCEPTION|am_anr|am_crash: \[|Duplicate ID|DeferFlushOpWorker|WATCHDOG KILLING|logcat dropped|Kernel panic|Out of memory" |
python3 -u -c '
import sys,time,re
t={}
for l in iter(sys.stdin.buffer.readline,b""):
    l=l.decode("utf8","replace").rstrip(); k=re.sub(r"\d+","N",l[31:110])
    if time.time()-t.get(k,0)>60: t[k]=time.time(); print(l[:180],flush=True)'
