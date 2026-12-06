#!/bin/sh

echo "create version.html info start"

VERSION_HTML=/var/tmp/version.gch	
TMP_VERSION_HTML=/home/httpd/version.gch
touch $VERSION_HTML
touch $TMP_VERSION_HTML

type=$1
if [ "2" = "$type" -a "5" = "$type"  ] ; then
	type=2
fi


echo "<%" >$VERSION_HTML
echo "IMPORT FILE \"common_gch.gch\";" >>$VERSION_HTML
echo "//解析url参数 格式 /usr=123&psw=123&version.gch" >>$VERSION_HTML
echo "	var URL=getenv(\"REDIRECT_SCRIPT\");" >>$VERSION_HTML
echo "	var usr = \"\", psw = \"\";" >>$VERSION_HTML
echo "	var key = \"\", value = \"\";" >>$VERSION_HTML
echo "	var start = 0;" >>$VERSION_HTML
echo "	var flag = -1;" >>$VERSION_HTML
echo "	var kvstr[10];" >>$VERSION_HTML
echo "	var sep = 0;" >>$VERSION_HTML
echo "	var i = 0;" >>$VERSION_HTML
echo "	" >>$VERSION_HTML
echo "	//按“&”分隔出Key-Value对" >>$VERSION_HTML
echo "	while (1)" >>$VERSION_HTML
echo "	{" >>$VERSION_HTML
echo "		sep = strstr(URL, start, \"&\");" >>$VERSION_HTML
echo "		if (sep <= 0)" >>$VERSION_HTML
echo "		{" >>$VERSION_HTML
echo "			break;" >>$VERSION_HTML
echo "		}" >>$VERSION_HTML
echo "	" >>$VERSION_HTML
echo "		log_gch(\"i=\" + i +\" start=\" + start + \" sep=\" + sep); ">>$VERSION_HTML
echo "		kvstr[i] = substr(URL, start, start + sep);" >>$VERSION_HTML
echo "		log_gch(\"kvstr[\" + i +\"]=\" + kvstr[i]); ">>$VERSION_HTML
echo "		start = start + sep + 1;" >>$VERSION_HTML
echo "		i++;" >>$VERSION_HTML	
echo "	}" >>$VERSION_HTML
echo "	" >>$VERSION_HTML
echo "	kvstr[i] = substr(URL, start, strlen(URL));" >>$VERSION_HTML
echo "	log_gch(\"i=\" + i +\" start=\" + start + \" sep=\" + sep); ">>$VERSION_HTML
echo "	log_gch(\"kvstr[\" + i +\"]=\" + kvstr[i]); ">>$VERSION_HTML
echo "	" >>$VERSION_HTML
echo "	//解析用户名和密码" >>$VERSION_HTML
echo "	while (i >= 0)" >>$VERSION_HTML
echo "	{" >>$VERSION_HTML
echo "		sep = strstr(kvstr[i], 0, \"=\");" >>$VERSION_HTML
echo "		if (sep > 0)" >>$VERSION_HTML
echo "		{" >>$VERSION_HTML
echo "			log_gch(\"i=\" + i +\" kvstr=\" + kvstr[i] + \" sep=\" + sep); ">>$VERSION_HTML
echo "			key = substr(kvstr[i], 0, sep);" >>$VERSION_HTML
echo "			log_gch(\"key=\" + key); ">>$VERSION_HTML
echo "			value = substr(kvstr[i], sep + 1, strlen(kvstr[i]));" >>$VERSION_HTML
echo "			if (key == \"usr\")" >>$VERSION_HTML
echo "			{" >>$VERSION_HTML
echo "				//获取账号名" >>$VERSION_HTML
echo "				usr = value;" >>$VERSION_HTML
echo "			}" >>$VERSION_HTML

echo "			if (key == \"psw\")" >>$VERSION_HTML
echo "			{" >>$VERSION_HTML
echo "				//获取密码" >>$VERSION_HTML
echo "				psw = value;" >>$VERSION_HTML
echo "			}" >>$VERSION_HTML
echo "		}" >>$VERSION_HTML
echo "		" >>$VERSION_HTML
echo "		i--;" >>$VERSION_HTML
echo "	}" >>$VERSION_HTML
echo "	" >>$VERSION_HTML
echo "	if (usr != \"\" && psw != \"\")" >>$VERSION_HTML
echo "	{" >>$VERSION_HTML
echo "		flag = 0;" >>$VERSION_HTML
echo "	}" >>$VERSION_HTML
	
echo "	log_gch(\"****************************usr=\"+usr+\" psw=\"+psw);" >>$VERSION_HTML
echo "	if(flag == 0){" >>$VERSION_HTML
echo "		var FP_OBJNAME  = \"OBJ_USERINFO_ID\";" >>$VERSION_HTML
echo "		var FP_HANDLE = create_paralist();" >>$VERSION_HTML
echo "		get_inst(FP_HANDLE, FP_OBJNAME, \"IGD.AU1\");" >>$VERSION_HTML
echo "		var userAdmin = get_para(FP_HANDLE, \"Username\");" >>$VERSION_HTML
echo "		var passAdmin = get_para(FP_HANDLE, \"Password\");" >>$VERSION_HTML
echo "		destroy_paralist(FP_HANDLE);" >>$VERSION_HTML		
echo "		FP_HANDLE = create_paralist();" >>$VERSION_HTML
echo "		get_inst(FP_HANDLE, FP_OBJNAME, \"IGD.AU2\");" >>$VERSION_HTML
echo "		var userUser = get_para(FP_HANDLE, \"Username\");" >>$VERSION_HTML
echo "		var passUser = get_para(FP_HANDLE, \"Password\");" >>$VERSION_HTML
echo "		destroy_paralist(FP_HANDLE);" >>$VERSION_HTML
echo "		 //判断账号密码是否正确" >>$VERSION_HTML
echo "		 log_gch(\"****************************usr=\"+usr+\" psw=\"+psw);" >>$VERSION_HTML	 
echo "		if((usr == userAdmin)&&(passAdmin == psw))" >>$VERSION_HTML
echo "		{" >>$VERSION_HTML
echo "			flag = 0;" >>$VERSION_HTML
echo "		}" >>$VERSION_HTML
echo "		else" >>$VERSION_HTML
echo "		{" >>$VERSION_HTML
echo "			flag = -1;" >>$VERSION_HTML
echo "		}" >>$VERSION_HTML
echo "    }" >>$VERSION_HTML
echo "%>" >>$VERSION_HTML
echo "<%if(-1 == flag){%>" >>$VERSION_HTML
echo "<HTML>" >>$VERSION_HTML
echo "<HEAD><TITLE>version</TITLE></HEAD>" >>$VERSION_HTML
echo "<BODY BGCOLOR=\"#FFFFFF\" TEXT=\"#000000\" LINK=\"#2020ff\" VLINK=\"#4040cc\">" >>$VERSION_HTML
echo "<H2>Sorry,Your input is error,please Check!</H2>" >>$VERSION_HTML
echo "</BODY>" >>$VERSION_HTML
echo "</HTML>" >>$VERSION_HTML		
echo "<%}else {%>" >>$VERSION_HTML
echo "<!DOCTYPE html PUBLIC \"-//W3C\/\/DTD XHTML 1.0 Transitional//EN\"\"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd\">"   >> $VERSION_HTML
echo "<html xmlns=\"http://www.w3.org/1999/xhtml\">" >>$VERSION_HTML
echo "<% set_language(\"langcn.conf\"); %>" >>$VERSION_HTML
echo "<script language = \"javascript\">" >>$VERSION_HTML
echo "<% IMPORT FILE \"js/common.js\";%>" >>$VERSION_HTML
echo "</script>" >>$VERSION_HTML

echo "<head>" >>$VERSION_HTML
echo "<META HTTP-EQUIV=\"pragma\" CONTENT=\"no-cache\">" >>$VERSION_HTML
echo "<META HTTP-EQUIV=\"Cache-Control\" CONTENT=\"no-cache, must-revalidate\">" >>$VERSION_HTML
echo "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" />" >>$VERSION_HTML
echo "<LINK REL=\"stylesheet\" HREF=\"css/mystyles.css\" TYPE=\"text/css\" />" >>$VERSION_HTML
echo "<title>版本信息</title>" >>$VERSION_HTML

echo "<style type=\"text/css\">" >>$VERSION_HTML

echo "font.tip" >>$VERSION_HTML
echo "{" >>$VERSION_HTML
echo "	color:white;" >>$VERSION_HTML
echo "	font-weight:bold; " >>$VERSION_HTML
echo "	font-size:13px;" >>$VERSION_HTML
echo "	font-family: SimSun;" >>$VERSION_HTML
echo "	line-height:1.5;" >>$VERSION_HTML
echo "	margin-left:20px;" >>$VERSION_HTML
echo "}" >>$VERSION_HTML

echo "font.title" >>$VERSION_HTML
echo "{" >>$VERSION_HTML
echo "	color:white;" >>$VERSION_HTML
echo "	font-weight:bold; " >>$VERSION_HTML
echo "	font-size:20px;" >>$VERSION_HTML
echo "	font-family: SimSun;" >>$VERSION_HTML
echo "	line-height:2;" >>$VERSION_HTML
echo "}" >>$VERSION_HTML

echo "div.transbox" >>$VERSION_HTML
echo "{" >>$VERSION_HTML
echo "	background-color: black;" >>$VERSION_HTML
echo "	filter: alpha(opacity=80);" >>$VERSION_HTML
echo "	opacity: 0.8;" >>$VERSION_HTML
echo "	-moz-opacity:0.8;" >>$VERSION_HTML
echo "	margin: 5px;" >>$VERSION_HTML
echo "}" >>$VERSION_HTML

echo "table" >>$VERSION_HTML
echo "{" >>$VERSION_HTML
echo "	table-layout:fixed;" >>$VERSION_HTML      
echo "}" >>$VERSION_HTML
echo "td" >>$VERSION_HTML
echo "{" >>$VERSION_HTML
echo "	width:100%;" >>$VERSION_HTML
echo "	word-break:keep-all;" >>$VERSION_HTML     
echo "	white-space:nowrap;" >>$VERSION_HTML     
echo "	overflow:hidden;" >>$VERSION_HTML         
echo "	text-overflow:ellipsis;" >>$VERSION_HTML  
echo "}" >>$VERSION_HTML

echo "</style>" >>$VERSION_HTML

echo "</head>" >>$VERSION_HTML
echo "<body onload=\"pageFresh()\" style=\"background:url(img/bgpng.png) no-repeat;background-repeat:no-repeat; background-size:cover;-moz-background-size:100% 100%;\">" >>$VERSION_HTML
echo "<div class=\"transbox\">" >>$VERSION_HTML
echo "<table id=\"table1\" align=\"center\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" width=\"100%\" height=\"40px\">" >>$VERSION_HTML
echo "<tr>" >>$VERSION_HTML
echo "<td align=\"center\" valign=\"middle\">" >>$VERSION_HTML
echo "<font class=\"title\">版本信息</font>" >>$VERSION_HTML
echo "</td>" >>$VERSION_HTML
echo "</tr>" >>$VERSION_HTML
echo "</table>" >>$VERSION_HTML
echo "</div>" >>$VERSION_HTML

count=0
max_count=40

BundleInfo="/var/tmp/BundleInfo"
touch $BundleInfo
sidbg 1 DB p CMCCBundleInfo | grep -e 'BundleName\|JarStatus\|Version\|Status\|</Row>' > $BundleInfo
cur_count=`cat $BundleInfo | wc -l`
if [ $cur_count -gt $max_count ] ; then
	max_count=$cur_count
fi

add_parm() {
	echo "<tr>" >>$VERSION_HTML
	echo "<td>" >>$VERSION_HTML
	echo "<font class=\"tip\">$1: $2 </font> <br>" >>$VERSION_HTML
	echo "</td>" >>$VERSION_HTML
	echo "</tr>" >>$VERSION_HTML
	count=`expr $count + 1`
}

add_blank() {
	for i in $(seq 1 $1)  
	do   
		echo "<tr>" >>$VERSION_HTML
		echo "<td>" >>$VERSION_HTML
		echo "<font class=\"tip\"></font> <br>" >>$VERSION_HTML
		echo "</td>" >>$VERSION_HTML
		echo "</tr>" >>$VERSION_HTML
		count=`expr $count + 1`
	done
}

add_parm_id() {
	parm_val=`sismac $type $2 | sed -n '2p'`
	echo "<tr>" >>$VERSION_HTML
	echo "<td>" >>$VERSION_HTML
	echo "<font class=\"tip\">$1[ID: $2]: $parm_val </font> <br>" >>$VERSION_HTML
	echo "</td>" >>$VERSION_HTML
	echo "</tr>" >>$VERSION_HTML
	count=`expr $count + 1`
}

add_item() {
	echo "<tr>" >>$VERSION_HTML
	echo "<td>" >>$VERSION_HTML
	echo "<font class=\"tip\">$1 </font> <br>" >>$VERSION_HTML
	echo "</td>" >>$VERSION_HTML
	echo "</tr>" >>$VERSION_HTML
	count=`expr $count + 1`
}

echo "<table align=\"center\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" width=\"100%\">" >>$VERSION_HTML
echo "<tr>" >>$VERSION_HTML

echo "<td>" >>$VERSION_HTML

echo "<div class=\"transbox\">" >>$VERSION_HTML
echo "<table align=\"center\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" width=\"100%\">" >>$VERSION_HTML
count=0
add_blank 1
PRI_CODE=`awk -F ":" '{ printf $2 }' /userconfig/flag_type`
PRI_INFO=`cat /etc/init.d/regioncode | grep $PRI_CODE | awk -F ":" '{print $2}`     
if [ $PRI_CODE -eq 0 ] ; then
PRI_INFO="Default"
fi
add_parm "地区码" "$PRI_CODE $PRI_INFO"

PRODUCT=`cat /proc/zxic/boardtype`
add_parm "产品" "$PRODUCT"

SOFT_VER=`cat /proc/zxic/softVersion`
add_parm "软件版本" "$SOFT_VER"

HW_VER=`cat /proc/zxic/hardVersion`
add_parm "硬件版本" "$HW_VER"

BOOT_VER=`cat /proc/zxic/bootVersion`
add_parm "UBOOT版本" "$BOOT_VER"

OSGI=`cat /proc/zxic/osgi`
add_parm "OSGI版本" "$OSGI"

PHAPP=`cat /proc/zxic/phapp`
add_parm "PHAPP版本" "$PHAPP"

SVN_VER=`cat /etc/db_tbl_def.xml | grep SvnValue | awk -F"\"" '{ printf $16 }'`
add_parm "版本SVN" "$SVN_VER"

VERDATE=`cat /proc/zxic/verdate`
add_parm "编译时间" "$VERDATE"

add_blank 1

RMS_URL=`sidbg 1 DB p MgtServer | grep "\"URL\"" | awk -F"\"" '{ printf $4 }'`
add_parm "RMS地址" "$RMS_URL"

BMS_URL=`sidbg 1 DB p MobileAppInfo | grep SpMgtURL | awk -F"\"" '{printf $4}'`
add_parm "BMS地址" "$BMS_URL"

BMS_PORT=`sidbg 1 DB p MobileAppInfo | grep SpPort | awk -F"\"" '{printf $4}'`
add_parm "BMS端口" "$BMS_PORT"

add_blank 1

#循环遍历所有WAN连接，在页面上显示相关信息
WAN_NUM=$(sidbg 1 DB p WANC | grep -c \"WANCName\")
i=1
#用于统计IP类型的WAN连接，后面区分DHCP和STATIC时使用
IP_NUM=0
#用于统计v6类型的WAN连接，后面区分显示地址获取方式时使用
V6_NUM=0
while [ $i -le $WAN_NUM ]
	do
		WANCName=$(sidbg 1 DB p WANC | grep -e \"WANCName\"|grep -n ""|grep "$i": | awk -F"\"" '{printf "%s",$4}')
		ConnType=$(sidbg 1 DB p WANC | grep -e ConnType|grep -n ""|grep "$i": | awk -F"\"" '{printf "%d",$4}')
		WANCType=$(sidbg 1 DB p WANC | grep -e WANCType|grep -n ""|grep "$i": | awk -F"\"" '{printf "%d",$4}')
		IPMode=$(sidbg 1 DB p WANC | grep -e IPMode|grep -n ""|grep "$i": | awk -F"\"" '{printf "%d",$4}')
		#显示连接名
		add_parm "$i.WANCName" "$WANCName"
		#显示连接类型
		#ConnType为4时表示该连接是桥
		if [ $ConnType -eq 4 ] ; then
			add_parm "&nbsp;WANCType" "Bridged"
		#ConnType为1时表示该连接是路由
		elif [ $ConnType -eq 1 ] ; then
			#WANCType为0时表示该连接是PPPOE
			if [ $WANCType -eq 0 ] ; then
				add_parm "&nbsp;WANCType" "PPPOE"	
			#WANCType为1时表示该连接是IP
			elif [ $WANCType -eq 1 ] ; then
				#V4时，显示DHCP或STATIC
				if [ $IPMode -eq 1 ] ; then
					IP_NUM=$(($IP_NUM+1))
					Addressingtype=$(sidbg 1 DB p WANCIP | grep -e Addressingtype|grep -n ""|grep "$IP_NUM": | awk -F"\"" '{printf "%d",$4}')
					#Addressingtype为1时表示该连接是DHCP
					if [ $Addressingtype -eq 0 ] ; then
						add_parm "&nbsp;WANCType" "DHCP"
					#Addressingtype为1时表示该连接是STATIC
					elif [ $Addressingtype -eq 1 ] ; then
						add_parm "&nbsp;WANCType" "STATIC"
					fi
				#V6或双栈时，显示IP
				else
					add_parm "&nbsp;WANCType" "IP"
				fi
			fi
				
		fi
		#显示v4、v6或双栈
		#IPMode：1-IPV4，2-IPV6，3-IPV4/IPV6
		if [ $IPMode -eq 1 ] ; then
			add_parm "&nbsp;IPMode" "IPV4"
		elif [ $IPMode -eq 2 ] ; then
			add_parm "&nbsp;IPMode" "IPV6"
		elif [ $IPMode -eq 3 ] ; then
			add_parm "&nbsp;IPMode" "IPV4/IPV6"	
		fi
		#V6或双栈时，显示相关地址获取方式
		if [ $IPMode -ge 2 ] ; then
			V6_NUM=$(($V6_NUM+1))
			GuaSrc=$(sidbg 1 DB p DSSCfg | grep -e GuaSrc|grep -n ""|grep "$V6_NUM": | awk -F"\"" '{printf "%d",$4}')
			GatewayV6Src=$(sidbg 1 DB p DSSCfg | grep -e GatewayV6Src|grep -n ""|grep "$V6_NUM": | awk -F"\"" '{printf "%d",$4}')
			DnsV6Src=$(sidbg 1 DB p DSSCfg | grep -e DnsV6Src|grep -n ""|grep "$V6_NUM": | awk -F"\"" '{printf "%d",$4}')
			PrefixSrc=$(sidbg 1 DB p DSSCfg | grep -e PrefixSrc|grep -n ""|grep "$V6_NUM": | awk -F"\"" '{printf "%d",$4}')
			#全局地址获取方式，1-SLAAC，2-STATIC，3-DHCPv6，7-自适应
			if [ $GuaSrc -eq 1 ] ; then
				add_parm "&nbsp;GuaSrc" "SLAAC"
			elif [ $GuaSrc -eq 2 ] ; then
				add_parm "&nbsp;GuaSrc" "STATIC"
			elif [ $GuaSrc -eq 3 ] ; then
				add_parm "&nbsp;GuaSrc" "DHCPv6"
			elif [ $GuaSrc -eq 7 ] ; then
				add_parm "&nbsp;GuaSrc" "AUTO_MODE"
			fi
			#网关获取方式，1-SLAAC，2-STATIC，7-自适应
			if [ $GatewayV6Src -eq 1 ] ; then
				add_parm "&nbsp;GatewayV6Src" "SLAAC"
			elif [ $GatewayV6Src -eq 2 ] ; then
				add_parm "&nbsp;GatewayV6Src" "STATIC"
			elif [ $GatewayV6Src -eq 7 ] ; then
				add_parm "&nbsp;GatewayV6Src" "AUTO_MODE"
			fi
			#DNS获取方式，1-SLAAC，2-STATIC，3-DHCPv6，7-自适应
			if [ $DnsV6Src -eq 1 ] ; then
				add_parm "&nbsp;DnsV6Src" "SLAAC"
			elif [ $DnsV6Src -eq 2 ] ; then
				add_parm "&nbsp;DnsV6Src" "STATIC"
			elif [ $DnsV6Src -eq 3 ] ; then
				add_parm "&nbsp;DnsV6Src" "DHCPv6"
			elif [ $DnsV6Src -eq 7 ] ; then
				add_parm "&nbsp;DnsV6Src" "AUTO_MODE"
			fi
			#前缀获取方式，2-STATIC，3-DHCPv6
			if [ $PrefixSrc -eq 2 ] ; then
				add_parm "&nbsp;PrefixSrc" "STATIC"
			elif [ $PrefixSrc -eq 3 ] ; then
				add_parm "&nbsp;PrefixSrc" "DHCPv6"
			fi
		fi
		
		i=$(($i+1))
	done

add_blank `expr $max_count - $count + 1`
echo "</table>" >>$VERSION_HTML
echo "</div>" >>$VERSION_HTML
echo "</td>" >>$VERSION_HTML

echo "<td>" >>$VERSION_HTML
echo "<div class=\"transbox\">" >>$VERSION_HTML
echo "<table align=\"center\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" width=\"100%\">" >>$VERSION_HTML
count=0
add_blank 1
add_parm_id "PD" 34816
add_parm_id "VID" 32772
add_parm_id "PONMAC" 32769
add_parm_id "PONLOID" 2180
add_parm_id "FKUpgrade" 32771
add_parm_id "PONPASSWD" 2181
add_parm_id "EPONSN" 2182
add_parm_id "VENDORID" 2176
add_parm_id "GPONSN" 2177
add_parm_id "GPONPWD" 2178
add_parm_id "OUI" 768
add_parm_id "SN" 512
add_parm_id "MAC1" 256
add_parm_id "MAC2" 257
add_parm_id "MAC3" 258
add_parm_id "MAC4" 259
add_parm_id "MAC5" 260
add_parm_id "MAC6" 261
add_parm_id "MAC7" 262
add_parm_id "MAC8" 263
add_parm_id "SSID1" 1024
add_parm_id "WEPKEY1" 1280
add_parm_id "PSKKEY1" 1312
add_parm_id "SSID2" 1025
add_parm_id "WEPKEY2" 1284
add_parm_id "PSKKEY2" 1313
add_parm_id "SSID5" 1028
add_parm_id "WEPKEY5" 1296
add_parm_id "PSKKEY5" 1316
add_parm_id "USERNAME" 1537
add_parm_id "USERPASSWD" 1793
add_parm_id "MODELID" 2183
add_parm_id "VERSIONMODE" 32770
add_parm_id "HLTMODE" 2193
add_blank `expr $max_count - $count + 1`
echo "</table>" >>$VERSION_HTML
echo "</div>" >>$VERSION_HTML
echo "</td>" >>$VERSION_HTML

echo "<td>" >>$VERSION_HTML
echo "<div class=\"transbox\">" >>$VERSION_HTML
echo "<table align=\"center\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" width=\"100%\">" >>$VERSION_HTML
count=0
add_blank 1

while read line
do
	if [ "$line" = "</Row>" ]; then
		add_blank 1
	else
		str=`echo $line | awk -F "\"" '{ printf "%s: %s", $2, $4 }'`
		add_item "$str"
	fi	
done < $BundleInfo

add_blank `expr $max_count - $count + 1`

rm -f $BundleInfo
echo "</table>" >>$VERSION_HTML
echo "</div>" >>$VERSION_HTML
echo "</td>" >>$VERSION_HTML

echo "</tr>" >>$VERSION_HTML
echo "</table>" >>$VERSION_HTML
echo "</body>" >>$VERSION_HTML
echo "</html>" >>$VERSION_HTML
echo "<%}%>" >>$VERSION_HTML

cp $VERSION_HTML $TMP_VERSION_HTML
rm -f  $VERSION_HTML
echo "create version.html info end"

