#!/bin/sh

#获取产品型号
echo ProductClass:`sidbg 1 DB p DevInfo | grep -w ProductClass | awk -F 'val' '{print $2}' | cut -d'"' -f2`
#获取序列号
echo SerialNumber:`sidbg 1 DB p DevInfo | grep -w SerialNumber | awk -F 'val' '{print $2}' | cut -d'"' -f2`
#获取软件版本号
echo SoftwareVer:`sidbg 1 DB p DevInfo | grep -w SoftwareVer | awk -F 'val' '{print $2}' | cut -d'"' -f2`
#获取硬件版本号
echo HardwareVer:`sidbg 1 DB p DevInfo | grep -w HardwareVer | awk -F 'val' '{print $2}' | cut -d'"' -f2`
#获取uboot版本号
echo BootVer:`sidbg 1 DB p DevInfo | grep -w BootVer | awk -F 'val' '{print $2}' | cut -d'"' -f2`
#获取CPU型号
echo CpuClass:`sidbg 1 DB p DevInfo | grep -w CpuClass | awk -F 'val' '{print $2}' | cut -d'"' -f2`
#获取MAC地址
echo MAC=`sismac 2 256 | sed -n 2p | sed 's/ /:/g' | cut -c -17`
