#!/bin/sh

route_table_list=`ip rule | grep lookup | awk -F 'lookup' '{print $2}' | awk -F ' ' '{print $1}' | sort | uniq`

echo ============start gather ip route info ===============

echo ip rule:
ip rule list

for table in ${route_table_list}
do
        echo -e "\ntable:${table}"
        ip route list table ${table}
done

echo ============end gather ip route info ===============
