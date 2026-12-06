#!/bin/sh

#定义需要关注的进程名
PROCESS="pc cspd gpon_omci phoneapp httpd voip ctsgw_proxyd osgid java health"

#can not copy mem pagemap dir
NEED_DIRS="fdinfo map_files ns fd"  
NEED_FILES="auxv cgroup cmdline comm coredump_filter cpuset environ gid_map limits"
NEED_FILES="${NEED_FILES} maps mountinfo mounts mountstats oom_adj oom_score oom_score_adj"
NEED_FILES="${NEED_FILES} setgroups smaps stat statm status syscall timers uid_map wchan"


TARGET_DIR="/tmp/health/gather"
TMP_TARGET_DIR="/tmp/process"

if [ ! -d "${TARGET_DIR}/proc" ];then
        mkdir -p "${TARGET_DIR}/proc"
fi

if [ ! -d ${TMP_TARGET_DIR} ];then
        mkdir -p ${TMP_TARGET_DIR}
fi

rm -rf ${TMP_TARGET_DIR}/*
cd ${TMP_TARGET_DIR}
#获取关注的进程名对应的pid号信息。
pids=`pidof ${PROCESS}`
local sub_pid=
for sub_pid in ${pids}
do
	if [ ! -d "${TMP_TARGET_DIR}/${sub_pid}" ];then
		mkdir -p "${TMP_TARGET_DIR}/${sub_pid}"
	fi
	for sub_dir in ${NEED_DIRS} ${NEED_FILES}
	do
		cp -Rf /proc/${sub_pid}/${sub_dir} ${TMP_TARGET_DIR}/${sub_pid}/${sub_dir}
	done
	#打包关注的进程信息文件
	tar zcvf ${TARGET_DIR}/proc/${sub_pid}.tar.gz ./${sub_pid}
	rm -rf ${TMP_TARGET_DIR}/${sub_pid}
done
rm -rf ${TMP_TARGET_DIR}
