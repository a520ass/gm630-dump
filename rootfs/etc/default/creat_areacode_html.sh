#!/bin/sh

start_string="<!DOCTYPE html>\n
\n<html>
\n<head>\n
\t<title>选择地区码</title>\n
\t<meta http-equiv=\"Content-Type\" content=\"text/html;charset=utf-8\">\n
\t<meta http-equiv=\"X-UA-Compatible\" content=\"IE=edge\">\n
\t<style>\n
\t\tbody {\n
\t\t\tmargin: auto;\n
\t\t\tpadding: auto;\n
\t\t}\n
\t\t.rect-div {\n
\t\t\tborder: solid 4px black;\n
\t\t}\n
\t\t.margin-rect {\n
\t\t\tposition: relative;\n
\t\t\tmargin: 15% auto;\n
\t\t\tpadding: auto;\n
\t\t\theight: 400px;\n 
\t\t\twidth: 900px;\n
\t\t}\n
\t\t.inner-rect {\n
\t\t\tposition: relative;\n
\t\t\tmargin: 1% auto;\n
\t\t\theight: 300px;\n
\t\t\twidth: 800px;\n
\t\t}\n
\t\t.top-rect {\n
\t\t\tposition: relative;\n
\t\t\tmargin: 1% auto;\n
\t\t\theight: 30px;\n
\t\t\twidth: 800px;\n         
\t\t}\n
\t\t.bottom-rect {\n
\t\t\tposition: relative;\n
\t\t\tmargin: 1% auto;\n
\t\t\theight: 30px;\n
\t\t\twidth: 800px;\n
\t\t}\n
\t\ttd {\n
\t\t\twidth: 220px;\n
\t\t\tpadding: 8px;\n
\t\t}\n
\t\ttd p {\n
\t\t\tdisplay: inline;\n
\t\t\tpadding: 2px;\n
\t\t}\n
\t\ttd input {\n
\t\t\tdisplay:inline;\n
\t\t}\n
\t</style>\n
\t<script>\n
\t\tvar wait = 60;\n
\t\tfunction calcTime()\n
\t\t{\n
\t\t\tif(0 == wait) {\n
\t\t\t\tdocument.getElementById('areacodeform').submit();\n
\t\t\t} else {\n
\t\t\t\tdocument.getElementById('lefttime').innerHTML=\"剩余时间: \" + wait + \"s\";\n
\t\t\t\twait--;\n
\t\t\t\tsetTimeout(function(){calcTime()}, 1000);\n
\t\t\t}\n
\t\t}\n
\t</script>
\n</head>
\n<body onload=\"calcTime();\">\n
\t<div id=\"margin-rect\" class=\"rect-div margin-rect\">\n
\t\t<div id=\"top-rect\" class=\"top-rect\">\n
\t\t\t<span>\n
\t\t\t\t<p style=\"display:inline;float:left;\">请选择地区码</p>\n
\t\t\t\t<p id=\"lefttime\" style=\"display:inline;float:right\"></p>\n
\t\t\t</span>\n
\t\t</div>\n
\t\t<form method=\"GET\" id=\"areacodeform\" name=\"areacodeform\" action=\"/cgi-bin/areacode.cgi\">\n
\t\t\t<div id=\"inner-rect\" class=\"rect-div inner-rect\">\n
\t\t\t\t<table width=\"100%\">"


end_string="\t\t\t\t</table>   
\n\t\t\t</div>
\n\t\t\t<div id=\"bottom-rect\" class=\"bottom-rect\">
\n\t\t\t\t<input id=\"btn-submit\" style=\"float:right;border:solid 4px black;\" type=\"submit\" value=\"Submit\"/>
\n\t\t\t</div>
\n\t\t</form>
\n\t</div>
\n</body>
\n</html>\n"


creat_line ()
{
	case $1 in
		Jiangsu) REGION="江苏"
			REGIONCODE=300 ;;
		Xinjiang) REGION="新疆"
			REGIONCODE=301 ;;	
		Hainan) REGION="海南"
			REGIONCODE=302 ;;	
		Tianjin) REGION="天津"
			REGIONCODE=303 ;;	
		Anhui) REGION="安徽"
			REGIONCODE=304 ;;				
		Shanghai) REGION="上海"
			REGIONCODE=305 ;;
		Chongqing) REGION="重庆"
			REGIONCODE=306 ;;	
		Beijing) REGION="北京"
			REGIONCODE=307 ;;	
		Sichuan) REGION="四川"
			REGIONCODE=308 ;;	
		Shandong) REGION="山东"
			REGIONCODE=309 ;;	
		Guangdong) REGION="广东"
			REGIONCODE=310 ;;
		Hubei) REGION="湖北"
			REGIONCODE=311 ;;	
		Fujian) REGION="福建"
			REGIONCODE=312 ;;	
		Suzhou) REGION="苏州"
			REGIONCODE=313 ;;	
		Zhejiang) REGION="浙江"
			REGIONCODE=314 ;;				
		Shanxi) REGION="山西"
			REGIONCODE=315 ;;
		Hunan) REGION="湖南"
			REGIONCODE=316 ;;	
		Yunnan) REGION="云南"
			REGIONCODE=317 ;;	
		Xizang) REGION="西藏"
			REGIONCODE=318 ;;	
		Heilongjiang) REGION="黑龙江"
			REGIONCODE=319 ;;
		Guizhou) REGION="贵州"
			REGIONCODE=320 ;;				
		Shanxi2) REGION="陕西"
			REGIONCODE=321 ;;
		Hebei) REGION="河北"
			REGIONCODE=322 ;;	
		Ningxia) REGION="宁夏"
			REGIONCODE=323 ;;	
		Guangxi) REGION="广西"
			REGIONCODE=324 ;;	
		Jiangxi) REGION="江西"
			REGIONCODE=325 ;;
		Gansu) REGION="甘肃"
			REGIONCODE=326 ;;				
		Qinghai) REGION="青海"
			REGIONCODE=327 ;;
		Liaoning) REGION="辽宁"
			REGIONCODE=329 ;;	
		Jilin) REGION="吉林"
			REGIONCODE= 330;;	
		Neimeng) REGION="内蒙"
			REGIONCODE= 331;;	
		Henan) REGION="河南"
			REGIONCODE=332 ;;
		*) REGION= ;;
	esac
	if [ x$REGION != "x" ]; then
		echo -e "\t\t\t\t\t\t<td><input type=\"radio\" name=\"areacode\" value=\"$REGIONCODE\" checked /><p>$REGION:$REGIONCODE</p></td>" >> /var/tmp/index.html
	fi
}

creat_areacode_html ()
{
	if [ x$1 == "xgpon" ]; then
		echo "set gpon regioncode"
		echo -e $start_string > /var/tmp/index.html
		if [ -d /etc/gponcfg/ ]; then
			i=0
			for j in `ls /etc/gponcfg | grep "^db_default" | cut -d '_' -f 3`
			do
				if [ $i -eq 0 ]; then
					echo -e "\t\t\t\t\t<tr>" >> /var/tmp/index.html
					creat_line $j
				else if [ $i -eq 5 ]; then
					creat_line $j
					echo -e "\t\t\t\t\t</tr>" >> /var/tmp/index.html
					i=-1
				else
					creat_line $j
				fi
				fi
				let i=i+1
			done
			
			if [ $i -ne -1 ]; then
				echo -e "\t\t\t\t\t</tr>" >> /var/tmp/index.html
			fi
			
			echo -e $end_string >> /var/tmp/index.html
		else
			echo "no /etc/gponcfg, error"
			exit -1
		fi
	else if [ x$1 == "xepon" ]; then
		echo "set epon regioncode"
		echo -e $start_string > /var/tmp/index.html
		if [ -d /etc/eponcfg/ ]; then
			i=0
			for j in `ls /etc/eponcfg | grep "^db_default" | cut -d '_' -f 3`
			do
				if [ $i -eq 0 ]; then
					echo -e "\t\t\t\t\t<tr>" >> /var/tmp/index.html
					creat_line $j
				else if [ $i -eq 5 ]; then
					creat_line $j
					echo -e "\t\t\t\t\t</tr>" >> /var/tmp/index.html
					i=-1
				else
					creat_line $j
				fi
				fi
				let i=i+1
			done
			
			if [ $i -ne -1 ]; then
				echo -e "\t\t\t\t\t</tr>" >> /var/tmp/index.html
			fi
			
			echo -e $end_string >> /var/tmp/index.html
			
		else
			echo "no /etc/eponcfg, error"
			exit -1
		fi
	else if [ x$1 == "xdefault" ]; then
		echo "set default regioncode"
		echo -e $start_string > /var/tmp/index.html
		if [ -d /etc/ ]; then
			i=0
			for j in `ls /etc | grep "^db_default" | cut -d '_' -f 3`
			do
				if [ $i -eq 0 ]; then
					echo -e "\t\t\t\t\t<tr>" >> /var/tmp/index.html
					creat_line $j
				else if [ $i -eq 5 ]; then
					creat_line $j
					echo -e "\t\t\t\t\t</tr>" >> /var/tmp/index.html
					i=-1
				else
					creat_line $j
				fi
				fi
				let i=i+1
			done
			
			if [ $i -ne -1 ]; then
				echo -e "\t\t\t\t\t</tr>" >> /var/tmp/index.html
			fi
			
			echo -e $end_string >> /var/tmp/index.html
			
		else
			echo "no /etc, error"
			exit -1
		fi
	fi
	fi
	fi
}

PON_MODE_FILE=/proc/capability/ponmode
pon_mode=`cat $PON_MODE_FILE | grep 'ponmode' | sed -e 's/^ponmode: /\1/'`

mkdir /var/tmp/cgi-bin
cp /etc/default/areacode.cgi /var/tmp/cgi-bin
chmod a+x /var/tmp/cgi-bin/areacode.cgi

if [ -n "$pon_mode" ] ; then
	if [ $pon_mode -eq 8 ]; then # gpon
		creat_areacode_html gpon
	else
		if [ $pon_mode -eq 4 ] ; then # epon
			creat_areacode_html epon
		else
			creat_areacode_html default
		fi
	fi
else
	creat_areacode_html default
fi
