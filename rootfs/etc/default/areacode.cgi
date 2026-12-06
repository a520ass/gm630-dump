#!/bin/sh

# this sources bashlib into your current environment
echo "Content-type: text/plain"
echo ""
areacode=${QUERY_STRING#areacode=}   
echo "areacode is $areacode"
export PATH=$PATH:$PWD
siupgrade sdefconf $areacode -q >/dev/null 2>&1
echo "siupgrade sdefconf success!"