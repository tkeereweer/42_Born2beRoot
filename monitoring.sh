#! bin/bash

ARCH=$(uname -a)

CPU=$(lscpu | grep "Socket" | awk '{print $2}')
VCPU=$(nproc)

MEM_AV=$(free -m | grep "Mem" | awk '{print $2}')
MEM_USED=$(free -m | grep "Mem" | awk '{print $3}')
MEM_PRCNT=$(awk '{print $1/$2*100}' <<< "$MEM_USED $MEM_AV")

STOR_AV=$(df -h --total | grep "total" | awk '{print $2}' | cut -d "G" -f1)
STOR_USED=$(df -h --total | grep "total" | awk '{print $3}' | cut -d "G" -f1)
STOR_PRCNT=$(df -h --total | grep "total" | awk '{print $5}')

CPU_LOAD=$(mpstat 1 1 | tail -n 1 | awk '{print $12}' | awk '{print 100-$1}')

REBOOT=$(last reboot | head -n 1 | cut -d " " -f8-11)

PARTS=$(cat /etc/fstab | grep "/dev/mapper" | wc -l)
if [ $PARTS -gt 0 ]
then
        LVM="YES"
else
        LVM="NO"
fi

CONN=$(ss -tH state established | wc -l)

USERS=$(users | wc -w | awk '{print $1-1}')

IP=$(hostname -I | cut -d " " -f1)

MAC=$(ip link show | grep "link/ether" | awk '{print $2}')

SUDO=$(cat /var/log/sudo/sudo.log | grep "COMMAND" | wc -l)

wall """        #Architecture: $ARCH
        #CPU physical: $CPU
        #vCPU: $VCPU
        #Memory Usage: $MEM_USED/${MEM_AV}Mb ($MEM_PRCNT%)
        #Disk Usage: $STOR_USED/${STOR_AV}Gb ($STOR_PRCNT)
        #CPU Load: $CPU_LOAD%
        #Last Reboot: $REBOOT
        #LVM use: $LVM
        #Connections TCP: $CONN ESTABLISHED
        #User Log: $USERS
        #Network: IP $IP ($MAC)
        #Sudo: $SUDO
"""
