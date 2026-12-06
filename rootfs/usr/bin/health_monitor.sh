#!/bin/sh

#该脚本主要是用于监控health进程，防止health进程异常退出。

#启动health进程
start_health()
{
	while [ 1 ];
	do
		#这里不需要加后台运行符号，让该进程阻塞在这里，当进程异常退出时，
		#会进入下一次循环并将health进程重启
		health
		#这里等待1秒是为了，当需要停止监控health时，health不会被立即重启。
		sleep 1
	done
}

#关闭health进程
stop_health()
{
	killall health
	killall health_monitor.sh
}

usage()
{
	echo "usage:health_monitor.sh start/on/stop/off/help"
	echo "	start|on----start health_monitor"
	echo "	stop|off----stop health_monitor"
	echo "	help--------usage of health_monitor"
}
#判断是否需要启动health进程，暂时不判断，直接启动，并监控该进程。
case $1 in
	start|on)
		start_health
		;;
	stop|off)
		stop_health
		;;
	help)
		usage
		;;
	*)
		echo params is incorrect,please input correct params!
		usage
		;;
esac
