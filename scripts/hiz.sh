#!/bin/bash
# Animation frame times for launcher and SystemUI, screen verified on. Usage: hiz.sh
adb shell 'z=$(wm size | tail -1); z=${z##* }; W=${z%x*}; H=${z#*x}; up="input swipe $((W/2)) $((H*5/6)) $((W/2)) $((H*5/24)) 250"; echo "size $W $H: $up"; input keyevent KEYCODE_WAKEUP; sleep 1; wm dismiss-keyguard; input keyevent KEYCODE_HOME; sleep 2
for i in 1; do $up; sleep 1; input keyevent KEYCODE_HOME; sleep 1; cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; sleep 1; done
for p in launcher3 systemui; do dumpsys gfxinfo com.android.$p reset >/dev/null; done
for i in 1 2 3; do $up; sleep 1; input keyevent KEYCODE_HOME; sleep 1; cmd statusbar expand-settings; sleep 1; cmd statusbar collapse; sleep 1; done
dumpsys power 2>/dev/null | grep mWakefulness=; ps -A | grep -c dex2oat
for p in launcher3 systemui; do dumpsys gfxinfo com.android.$p framestats > /data/local/tmp/fs.txt; echo "$p $(grep -E "Total frames|Janky frames:|^(50|90|95)th percentile|Slow (UI|issue)|50th gpu|90th gpu" /data/local/tmp/fs.txt | sed "s/percentile//" | tr -s "\n " " ")"
# columns: 5 vsync, 8 perform traversals, 9 draw start, 12 issue draw, 13 swap, 14 completed (varies): print header once
grep -m1 "^Flags" /data/local/tmp/fs.txt; grep -E "^[0-9]+,[0-9]+," /data/local/tmp/fs.txt | tail -60 > /data/local/tmp/$p.csv; done'
for p in launcher3 systemui; do adb shell cat /data/local/tmp/$p.csv | tr -d '\r' | python3 -c "
import sys,statistics as s
H='Flags,FrameTimelineVsyncId,IntendedVsync,Vsync,InputEventId,HandleInputStart,AnimationStart,PerformTraversalsStart,DrawStart,FrameDeadline,FrameInterval,FrameStartTime,SyncQueued,SyncStart,IssueDrawCommandsStart,SwapBuffers,FrameCompleted,DequeueBufferDuration,QueueBufferDuration,GpuCompleted'.split(',')
R=[dict(zip(H,map(int,l.strip().split(',')[:20]))) for l in sys.stdin if l.count(',')>=19]
f=lambda a,b:round(s.median([(r[b]-r[a])/1e6 for r in R]),1)
if R: print('$p',len(R),'frames median ms: wait',f('IntendedVsync','HandleInputStart'),'input+anim',f('HandleInputStart','PerformTraversalsStart'),'layout',f('PerformTraversalsStart','DrawStart'),'record',f('DrawStart','SyncQueued'),'queue',f('SyncQueued','SyncStart'),'sync',f('SyncStart','IssueDrawCommandsStart'),'issue',f('IssueDrawCommandsStart','SwapBuffers'),'swap',f('SwapBuffers','FrameCompleted'),'dequeue',round(s.median([r['DequeueBufferDuration']/1e6 for r in R]),1))"; done
