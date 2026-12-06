#!/bin/sh

#
# Resume default configuration file
# 0 - Default, 1 - Russia, 2 - Lithuania, 3 - Romania, 4 - Singapore
#
USR_DB_CFG_TYPE_MAX=500
USR_DB_DEFAULT_CFG_XML=/userconfig/cfg/db_default_cfg.xml
USR_DB_USER_CFG_XML=$USR_DB_USER_CFG_XML
USR_DB_BACKUP_CFG_XML=/userconfig/cfg/db_backup_cfg.xml
USR_CFG_TYPE_FILE=/userconfig/flag_type

### 国家码
#ETC_DB_DEFAULT_CFG_XML=/etc/db_default_cfg.xml
ETC_DB_RUSSIA_CFG_XML=/etc/db_default_Russia_cfg.xml
ETC_DB_LITHUANIA_CFG_XML=/etc/db_default_Lithuania_cfg.xml
ETC_DB_ROMANIA_CFG_XML=/etc/db_default_Romania_cfg.xml
ETC_DB_SINGAPORE_CFG_XML=/etc/db_default_Singapore_cfg.xml

### 地区码, 江苏、新疆、海南电信、四川、湖北、上海、重庆、北京、安徽、山东、广东
ETC_DB_JIANGSU_CFG_XML=/etc/db_default_Jiangsu_cfg.xml
ETC_DB_XINJIANG_CFG_XML=/etc/db_default_Xinjiang_cfg.xml
ETC_DB_HAINANDIANXIN_CFG_XML=/etc/db_default_Hainandianxin_cfg.xml
ETC_DB_SICHUAN_CFG_XML=/etc/db_default_Sichuan_cfg.xml
ETC_DB_HUBEI_CFG_XML=/etc/db_default_Hubei_cfg.xml
ETC_DB_SHANGHAI_CFG_XML=/etc/db_default_Shanghai_cfg.xml
ETC_DB_CHONGQING_CFG_XML=/etc/db_default_Chongqing_cfg.xml
ETC_DB_BEIJING_CFG_XML=/etc/db_default_Beijing_cfg.xml
ETC_DB_ANHUI_CFG_XML=/etc/db_default_Anhui_cfg.xml
ETC_DB_SHANDONG_CFG_XML=/etc/db_default_Shandong_cfg.xml
ETC_DB_GUANGDONG_CFG_XML=/etc/db_default_Guangdong_cfg.xml
ETC_DB_SUZHOU_CFG_XML=/etc/db_default_Suzhou_cfg.xml

ETC_DB_GUIZHOU_CFG_XML=/etc/db_default_Guizhou_cfg.xml
ETC_DB_SHANXI2_CFG_XML=/etc/db_default_Shanxi2_cfg.xml
ETC_DB_HEBEI_CFG_XML=/etc/db_default_Hebei_cfg.xml
ETC_DB_NINGXIA_CFG_XML=/etc/db_default_Ningxia_cfg.xml
ETC_DB_GUANGXI_CFG_XML=/etc/db_default_Guangxi_cfg.xml
ETC_DB_JIANGXI_CFG_XML=/etc/db_default_Jiangxi_cfg.xml
ETC_DB_GANSU_CFG_XML=/etc/db_default_Gansu_cfg.xml
ETC_DB_QINGHAI_CFG_XML=/etc/db_default_Qinghai_cfg.xml
ETC_DB_XIAN_CFG_XML=/etc/db_default_Xian_cfg.xml
ETC_DB_LIAONING_CFG_XML=/etc/db_default_Liaoning_cfg.xml
ETC_DB_JILIN_CFG_XML=/etc/db_default_Jilin_cfg.xml
ETC_DB_NEIMENG_CFG_XML=/etc/db_default_Neimeng_cfg.xml
ETC_DB_HENAN_CFG_XML=/etc/db_default_Henan_cfg.xml

ETC_DB_SHANXI_CFG_XML=/etc/db_default_Shanxi_cfg.xml
ETC_DB_TIANJIN_CFG_XML=/etc/db_default_Tianjin_cfg.xml
ETC_DB_FUJIAN_CFG_XML=/etc/db_default_Fujian_cfg.xml
ETC_DB_ZHEJIANG_CFG_XML=/etc/db_default_Zhejiang_cfg.xml
ETC_DB_YUNNAN_CFG_XML=/etc/db_default_Yunnan_cfg.xml
ETC_DB_XIZANG_CFG_XML=/etc/db_default_Xizang_cfg.xml
ETC_DB_HEILONGJIANG_CFG_XML=/etc/db_default_Heilongjiang_cfg.xml
ETC_DB_HAINANDIANXIN_CFG_XML=/etc/db_default_Hainandianxin_cfg.xml

#zxj add for EPON&GPON版本合一，需要根据pon模式动态拷贝预配置文件
PON_MODE_FILE=/proc/capability/ponmode
pon_mode=`cat $PON_MODE_FILE | grep 'ponmode' | sed -e 's/^ponmode: /\1/'`
if [ -n "$pon_mode" ] ; then
	if [ $pon_mode -eq 8 ]; then
		ETC_DB_DEFAULT_CFG_XML=/etc/gponcfg/db_default_cfg.xml
	else
		if [ $pon_mode -eq 4 ] ; then
			ETC_DB_DEFAULT_CFG_XML=/etc/eponcfg/db_default_cfg.xml	
		else
			echo "/proc/capability/ponmode read Error, db_default_cfg.xml unfind!"
		fi
	fi
else
	echo "/proc/capability/ponmode read failed! db_default_cfg.xml unfind!"

fi

chmod a+x /etc/default/creat_areacode_html.sh
. /etc/default/creat_areacode_html.sh

ETC_DB_REGIONCODE=/etc/init.d/regioncode

/bin/sh /etc/update_version.html.sh

copy_CFGFILE_by_REGIONCODE() {

	regioncode=$1	
	regionname=`busybox awk -F: -v regioncode="$regioncode" '$1==regioncode {print $2}' $ETC_DB_REGIONCODE`			
	echo "region code:$regioncode"	
	echo "region name:$regionname"			
	
	#zxj add for EPON&GPON版本合一，需要根据pon模式动态拷贝预配置文件
	pon_mode=`cat $PON_MODE_FILE | grep 'ponmode' | sed -e 's/^ponmode: /\1/'`
	if [ -n "$pon_mode" ] ; then
		if [ $pon_mode -eq 8 ]; then
 			ETC_DB_CFG_XML=/etc/gponcfg/db_default_${regionname}_cfg.xml	  
  		else
			if [ $pon_mode -eq 4 ] ; then
				ETC_DB_CFG_XML=/etc/eponcfg/db_default_${regionname}_cfg.xml	
			else
				echo "/proc/capability/ponmode read Error, db_default_cfg.xml unfind!"
			fi
  		fi
	else
		echo "/proc/capability/ponmode read failed! db_default_cfg.xml unfind!"
	fi

	if [ -f "$ETC_DB_CFG_XML" ]; then		
		busybox cmp $ETC_DB_CFG_XML $USR_DB_DEFAULT_CFG_XML 1>/dev/null 2>&1
		if [ $? -ne 0 ]; then
			echo "USR_DB_DEFAULT_CFG is different from ETC_DB_CFG!"
			echo "cp $ETC_DB_CFG_XML to $USR_DB_DEFAULT_CFG_XML "		
		cp -f $ETC_DB_CFG_XML  $USR_DB_DEFAULT_CFG_XML	
	else	    
			echo "USER_CFG is same as ETC_CFG, do not need copy"
		fi
	else	    
		echo "current : 0" > $USR_CFG_TYPE_FILE	
	fi	

}

if [ x$1 != xclean -a x$1 != xset ]; then
	# start up br0 for setting regioncode
	for i in 0 1 2 3
	do
	siswitch -spen $i 1
	done

	for i in 0 1 2 3
	do
	ethdriver_test -addbrdev $i 0 eth$i
	port_num=`cat /proc/capability/ethernetmac | grep eth$i | awk '{print $8}'`
	ethdriver_test -setdevinfo $i 0 $port_num 0 0 0
	ifconfig eth$i add fe80::2d0:d0ff:fe00:1/64
	done

	brctl addbr br0
	ifconfig br0 add fe80::2d0:d0ff:fe00:1/64 
	ifconfig br0 add fe80::1/64 
	ifconfig br0 hw ether 00:D0:D0:00:00:01 
	ifconfig br0 192.168.1.1 netmash 255.255.255.0

	for i in 0 1 2 3
	do
	brctl addif br0 eth$i
	brctl setbrport br0  eth$i $i 1
	brctl setpermits br0 $i 0xffffffff
	done

	ifconfig br0 up
	for i in 0 1 2 3
	do
	ifconfig eth$i up
	done

	# start up dhcp
	mkdir -p /var/lib/misc
	touch /var/lib/misc/udhcpd.leases

	udhcpd -f /etc/udhcpd.conf &

	# start up httpd
	/usr/sbin/httpd -p 192.168.1.1:8080 -h /var/tmp/
	
	# start up wifi
	cp /etc/Wireless/RT2860AP/MT7603E.bin  /wlan/
	cp /etc/Wireless/RT2860AP/RT2860AP.dat /wlan/
	
	insmod /kmodule/mt7603e_ap.ko
	echo 0 > /proc/wifi_hdswitch/on
	ifconfig wlan0 up
	
	iwpriv wlan0 set SSID=ZXIC_2G
	iwpriv wlan0 set AuthMode=WPA2PSK
	iwpriv wlan0 set EncrypType=AES
	iwpriv wlan0 set SSID=ZXIC_2G
	iwpriv wlan0 set WPAPSK=12345678
	iwpriv wlan0 set SSID=ZXIC_2G

	brctl addif br0 wlan0
	brctl setbrport br0 wlan0 4 1
	brctl setpermits br0 4 0xffffffff
fi

if [ x$1 == xclean ]; then
	#start clean everything
	for i in 0 1 2 3
	do
	ifconfig eth$i down
	brctl delif br0 eth$i
	done

	for i in 0 1 2 3
	do
	ethdriver_test -delbrdev $i 0 eth$i
	done
	
	# wlan0
	echo 1 > /proc/wifi_hdswitch/on
	ifconfig wlan0 down
	brctl delif br0 wlan0
	
	# delete wlan0

	ifconfig br0 down
	brctl delbr br0
	
	killall udhcpd
	killall httpd
fi

# set region code and replace DB xml
if [ x$1 == xset ]; then
	idx=`cat $USR_CFG_TYPE_FILE | grep 'current' | sed -e 's/^current \: /\1/'`
	idx_want=$idx
	if [ -n "$idx" ]; then   
		copy_CFGFILE_by_REGIONCODE $idx 
		if [ $idx -gt $USR_DB_CFG_TYPE_MAX ]; then
			echo "current : 0" > $USR_CFG_TYPE_FILE
			echo "  Warning: $idx unsupported, using default setting"
		fi
	else
		echo "current : 0" > $USR_CFG_TYPE_FILE
	fi
	
	idx=`cat $USR_CFG_TYPE_FILE | grep 'current' | sed -e 's/^current \: /\1/'`
	if [ $idx -eq 0 ]; then
		busybox cmp $ETC_DB_DEFAULT_CFG_XML $USR_DB_DEFAULT_CFG_XML 1>/dev/null 2>&1
		if [ $? -ne 0 ]; then
			echo "USR_DB_DEFAULT_CFG is different from ETC_DB_CFG!"
			echo "cp $ETC_DB_DEFAULT_CFG_XML to $USR_DB_DEFAULT_CFG_XML "		
			cp -f $ETC_DB_DEFAULT_CFG_XML $USR_DB_DEFAULT_CFG_XML
		else
			echo "USER_CFG is same as ETC_CFG, donot need copy"
		fi
	fi
	
	# set cp over flag
	if [ $idx_want -ne $idx ]; then
		echo "0" > /tmp/areacode_set
	else
		echo "1" > /tmp/areacode_set
		rm -f /userconfig/set_regioncode
	fi
fi
