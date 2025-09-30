#! bin/bash
ARCH=$(uname -a)

CPU=$(lscpu | grep "CPU(s)")

MEM_AV=$(free -h | awk 'NR==2' | cut -d " " -f12 | cut -d "G" -f1)
MEM_FREE=$(free -h | awk 'NR==2' | cut -d " " -f47 | cut -d "G" -f1)
MEM_USED=$(awk '{print $2-$1}' <<< "$MEM_FREE $MEM_AV")
MEM_PRCNT=$(awk '{print $1/$2*100}' <<< "$MEM_USED $MEM_AV")

STOR_AV=$(df -h --total | grep "total" | cut -d " " -f13 | cut -d "G" -f1)
STOR_USED=$(df -h --total | grep "total" | cut -d " " -f15 | cut -d "G" -f1)
STOR_PRCNT=$(df -h --total | grep "total" | cut -d " " -f21)

CPU_IDLE=$(mpstat 1 1 | awk 'NR==4' | cut -d " " -f42)
CPU_LOAD=$(awk '{print 100-$1}' <<< "$CPU_IDLE")

REBOOT=$(last reboot | head - n 1 | cut -d " " -f8-11)

CONN=$(ss -tH state etablished | wc -l)

USERS=$(users | wc -w)

IP=$(hostname -I | cut -d " " -f1)

MAC=$(ip link show | grep "link/ehter" | awk '{print $2}')

wall """	#Architecture: $ARCH
	#Memory Usage: $MEM_USED/${MEM_AV}Gb ($MEM_PRCNT%)
	#Disk Usage: $STOR_USED/${STOR_AV}Gb ($STOR_PRCNT)
	#CPU Load: $CPU_LOAD%
	#Last Reboot: $REBOOT
	#Connections TCP: $CONN ESTABLISHED
	#User Log: $USERS
	#Network: IP $IP ($MAC)
"""
