#!/system/bin/sh
# WARNING: trial build. At critical temperature this only logs; it does NOT power off.
# An unreadable sensor reads as 0. Fix both before unattended use (see SECURITY.md).
# T1E thermal guard. Limits are the stock thermal_sensor_config.xml values
# (milli C): CPU 95000; skin1 60000/74000/78000; skin0 68000; battery 68000.
F=/sys/devices/system/cpu
MAX=2000000
lim=$MAX
zone() { # name -> temp
	for z in /sys/class/thermal/thermal_zone*; do
		read -r t < $z/type
		if [ "$t" = "$1" ]; then read -r v < $z/temp; echo "${v:-0}"; return; fi
	done
	echo 0
}
hot=0
while :; do
	s0=$(zone skin0); s1=$(zone skin1); b=$(zone max17047_battery)
	c=0
	for f in /sys/devices/platform/coretemp.0/temp*_input; do
		read -r v < $f && [ "$v" -gt "$c" ] && c=$v
	done
	new=$MAX
	if [ "$s1" -ge 60000 ] || [ "$c" -ge 95000 ]; then new=1333000; fi
	if [ "$s1" -ge 74000 ]; then new=800000; fi
	# 2 C hysteresis (stock DebounceInterval) before going back up
	if [ "$new" -gt "$lim" ] && { [ "$s1" -ge 58000 ] || [ "$c" -ge 88000 ]; }; then new=$lim; fi
	if [ "$new" != "$lim" ]; then
		for p in $F/cpu[0-3]/cpufreq/scaling_max_freq; do echo $new > $p; done
		log -t t1e-thermal "cpu=$c skin0=$s0 skin1=$s1 batt=$b max_freq=$new"
		lim=$new
	fi
	# two readings in a row, so one bad ADC sample cannot power off
	if [ "$s1" -ge 78000 ] || [ "$s0" -ge 68000 ] || [ "$b" -ge 68000 ]; then
		hot=$((hot + 1))
		log -t t1e-thermal "CRITICAL $hot cpu=$c skin0=$s0 skin1=$s1 batt=$b"
		[ $hot -ge 2 ] && log -t t1e-thermal "would power off now (trial build)"
		sleep 5
	else
		hot=0
		sleep 10
	fi
done
