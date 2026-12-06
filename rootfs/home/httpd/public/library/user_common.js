
document.write('<script type="text/javascript" src="/library/jsonUtil.js"></script>');
document.write('<script type="text/javascript" src="/library/lang_ch.js"></script>');



var currentPageInst = null;
var servletName = "/common_page/gatewayManage.lua";
var isIframePage = false;



$(function() {
    if (window.top != window.self) {
        isIframePage = true;
    }
    
    dataTypeHandler.processDataOnload();

    if (null == currentPageInst) {
        if (typeof(Page) != "undefined") {
            currentPageInst = new Page();
        }
    } else {
        currentPageInst = window; //top window
    }
    pageProcessStart();

    dataTypeHandler.processDataSubmit();
});

function pageProcessStart() {

    pageProcessLang();
    try {
        if ("function" == typeof(eval(currentPageInst.updateAllCfg))) {
            currentPageInst.updateAllCfg();
        }
    } catch (e) {}

    try {
        if ("function" == typeof(eval(currentPageInst.registerEvent))) {
            currentPageInst.registerEvent();
        }
    } catch (e) {}

    try {
        if ("function" == typeof(eval(currentPageInst.updateSubInterval))) {
            currentPageInst.updateSubInterval();
        }
    } catch (e) {}
    registerCommonEvent();


    dataTypeHandler.processValidMsg();
}


function pageProcessLang() {
    dataTypeHandler.processDataText();
    try {
        if ("function" == typeof(eval(currentPageInst.initHtmlText))) {
            currentPageInst.initHtmlText();
        }
    } catch (e) {}
}


function bindDataTypeEvent(elm) {

    if (typeof(elm) == "undefined") {


        $.each($("[data-config]"), function(idx, elm) {
            if ($(elm).attr("__date-type-bind") == "true") {
                return 0;
            }
            $(elm).change(function() {
                var dataCfgObj = jsonUtil.createJsonObject($(this).attr("data-config"));
                jsonUtil.setByPath(cfgHandler.getCurrentJsonCfg(), dataCfgObj.conf, this.value);
                $(elm).attr("__date-type-bind", "true");
            });
        });
    } else {

        if ($(elm).attr("__date-type-bind") != "true") {
            $(elm).change(function() {
                var dataCfgObj = jsonUtil.createJsonObject($(this).attr("data-config"));
                jsonUtil.setByPath(cfgHandler.getCurrentJsonCfg(), dataCfgObj.conf, this.value);
            });
        }
    }

}

function registerCommonEvent() {

    bindDataTypeEvent();
}


var dataTypeHandler = new function() {
    function _arrPush(array, value) {
        var found = false;
        $.each(array, function(idx, val) {
            if (val == value) {
                found = true;
            }
        });

        if (!found) {
            array.push(value);
        }

    }

    function _getJsonVal(jsonObj, key) {
        if (jsonObj.constructor != window.Array) {
            return jsonObj[key];
        } else {

            var valArray = new Array();
            $.each(jsonObj, function(idx, val) {
                valArray.push(val[key]);
            });
            return valArray;
        }
    }

    function _dataTextFilter(val) {
        switch (val) {
            case ":":
            case ",":
            case " ":
                return true;
        }

        return false;
    }

    function _getConfVal(jsonCfg, confStr) {
        var dataCfgObj = jsonUtil.createJsonObject(confStr);
        if (dataCfgObj) {

            if (jsonUtil.isValid(dataCfgObj.cmdType) && (dataCfgObj.cmdType != jsonCfg.CmdType)) {

                return "";
            }

            return jsonUtil.getByPath(jsonCfg, dataCfgObj.conf);

        } else {
            return jsonUtil.getByPath(jsonCfg, confStr);
        }
    }

    function _processDataText() {
        $.each($("[data-text]"), function(idx, elm) {
            var textArray = $(elm).attr("data-text").split('+');
            var dataText = new String();
            for (i = 0; i < textArray.length; i++) {
                dataText += langJsonObj[textArray[i]];

            }

            if (($(elm).prop("tagName") == "INPUT")) {
                $(elm).val(dataText);
            } else {
                $(elm).html(dataText);
            }

            $(elm).removeAttr("data-text");
        });

        $.each($("[data-title]"), function(idx, elm) {
            var text = $(elm).attr("data-title");
            var dataText = langJsonObj[text];
            $(elm).attr("title", dataText);
            $(elm).attr("alt", dataText);
            $(elm).removeAttr("data-title");
        });
    }

    function _processValidMsg() {
        $.each($("[data-validMsg]"), function(idx, elm) {
            var dataRulesMsg = $.parseJSON($(elm).attr("data-validMsg"));
            $.each(dataRulesMsg, function(key, val) {
                $(elm).metadata().messages[key] = langJsonObj[val];
            });
        });
    }

    function _processDataOnload() {

        try {
            var dataOnload = $.parseJSON($("[data-onload]").attr("data-onload"));
            cfgHandler.getCfg(servletName, dataOnload.cmdType);

        } catch (e) {}

    }


    function _processDataSubmit() {

        $.each($("[data-submit]"), function(idx, elm) {

            $(elm).click(function() {
                var jsonCfg = cfgHandler.getCurrentJsonCfg();
                try {
                    var dataSubmit = $.parseJSON($("[data-submit]").attr("data-submit"));
                    jsonCfg["CmdType"] = dataSubmit.cmdType;

                } catch (e) {

                };

                cfgHandler.setCfg(servletName, jsonCfg, dataTypeHandler.processDataOnload);

            });
        });

    }



    function _processDataOption(jsonCfg) {

        var optArray = new Array();
        var optStr = "";

        $.each($("[data-option]"), function(idx, elm) {

            var dataOptArray = $(elm).attr("data-option").split("|");
            for (i = 0; i < dataOptArray.length; i++) {
                var jsonVal = jsonCfg;
                var itemArray = dataOptArray[i].split(".");
                for (j = 0; j < itemArray.length; j++) {
                    jsonVal = _getJsonVal(jsonVal, itemArray[j]);
                }

                $.each(jsonVal, function(idx, val) {
                    _arrPush(optArray, val);
                });
            }

            $.each(optArray, function(idx, val) {
                optStr += "<option value='" + val + "'>" + val + "</option>";
            })
            $(elm).html(optStr);
        });
    }

    function _processDataConfig(jsonCfg) {
        $.each($("[data-config]"), function(idx, elm) {
            var dataCfgPath = $(elm).attr("data-config");
            var dataCfgObj = jsonUtil.createJsonObject(dataCfgPath);
            var val = "";
            if (dataCfgObj) {

                if (jsonUtil.isValid(dataCfgObj.cmdType)) {
                    if (dataCfgObj.cmdType != jsonCfg.CmdType) {

                        return;
                    }
                }
                val = jsonUtil.getByPath(jsonCfg, dataCfgObj.conf);
            } else {

                alert("Data-config should be json string!");
                return;
            }

            if (($(elm).prop("tagName") == "INPUT")) {
                if ($(elm).attr("type") == "checkbox" || $(elm).attr("type") == "radio") {
                    $(elm).attr("checked", val);
                } else {
                    $(elm).val(val);
                }
            } else if ($(elm).prop("tagName") == "SELECT") {
                $(elm).val(val);
            } else {
                $(elm).html(val);
            }
        });
    }

    function _processDataStyle(jsonCfg) {
        $.each($("[data-style]"), function(idx, elm) {
            try {
                var dataStyle = $.parseJSON($(elm).attr("data-style"));

                var conf = jsonUtil.getByPath(jsonCfg, dataStyle.conf);

                if (conf == dataStyle.flag) {
                    $(elm).removeClass(dataStyle.off);
                    $(elm).addClass(dataStyle.on);
                } else {
                    $(elm).removeClass(dataStyle.on);
                    $(elm).addClass(dataStyle.off);
                }
            } catch (e) {}
        });
    }

    function _processDataTable(jsonCfg) {
        $.each($("[data-table]"), function(idx, elm) {
            try {
                var dataTable = $.parseJSON($(elm).attr("data-table"));


                var htmlStr = '<tr class="tableHeader">';
                for (var x in dataTable.header) {

                    htmlStr += '<td>' + langJsonObj[dataTable.header[x].replace("lang.", "")] + "</td>";
                }
                htmlStr += '</tr>';


                var data = dataTable.data;
                var conf = jsonUtil.getByPath(jsonCfg, data.conf);
                if (data.type == "string") {
                    var rowSplit = data.rowSplit;
                    var colSplit = data.colSplit;

                    var rowCfgArray = conf.split(rowSplit);
                    for (i = 0; i < rowCfgArray.length; i++) {
                        htmlStr += "<tr>";
                        var colCfgArray = rowCfgArray[i].split(colSplit);
                        for (j = 0; j < colCfgArray.length; j++) {
                            htmlStr += "<td>" + colCfgArray[j] + "</td>";
                        }
                        htmlStr += "</tr>";
                    }

                }


                $(elm).html(htmlStr);

            } catch (e) {

            }
        });
    }

    function _processDataSwitch(jsonCfg) {
        $.each($("[data-switch]"), function(idx, elm) {
            if ($(elm).attr("__data-switch__")) {
                return;
            } //
            try {
                var dataSwitch = $.parseJSON($(elm).attr("data-switch"));
                var classList = (dataSwitch.classes.replace(/(^\s*)|(\s*$)/g, "")).split(" "); //0-leftOn 1-leftOff 2-rightOn 3-rightOff
                var spanLeft = $(elm).find("span")[0];
                var spanRigth = $(elm).find("span")[1];
                var confVal = _getConfVal(jsonCfg, dataSwitch.conf);


                if (confVal == dataSwitch.sel["left"]) {
                    classList[0] != "null" ? $(spanLeft).addClass(classList[0]) : "";
                    classList[1] != "null" ? $(spanLeft).removeClass(classList[1]) : "";
                    classList[2] != "null" ? $(spanRigth).removeClass(classList[2]) : "";
                    classList[3] != "null" ? $(spanRigth).addClass(classList[3]) : "";
                } else if (confVal == dataSwitch.sel["right"]) {
                    classList[0] != "null" ? $(spanLeft).removeClass(classList[0]) : "";
                    classList[1] != "null" ? $(spanLeft).addClass(classList[1]) : "";
                    classList[2] != "null" ? $(spanRigth).addClass(classList[2]) : "";
                    classList[3] != "null" ? $(spanRigth).removeClass(classList[3]) : "";
                }


                $(elm).click(function() {
                    if ($(spanLeft).prop("className").indexOf(classList[0]) != -1) //left class is on
                    {
                        classList[0] != "null" ? $(spanLeft).removeClass(classList[0]) : "";
                        classList[1] != "null" ? $(spanLeft).addClass(classList[1]) : "";
                        classList[2] != "null" ? $(spanRigth).addClass(classList[2]) : "";
                        classList[3] != "null" ? $(spanRigth).removeClass(classList[3]) : "";
                    } else {
                        classList[0] != "null" ? $(spanLeft).addClass(classList[0]) : "";
                        classList[1] != "null" ? $(spanLeft).removeClass(classList[1]) : "";
                        classList[2] != "null" ? $(spanRigth).removeClass(classList[2]) : "";
                        classList[3] != "null" ? $(spanRigth).addClass(classList[3]) : "";
                    }

                });

                $(elm).attr("__data-switch__", true);

            } catch (e) {

            };
        });
    }

    return {
        processDataText: function() {
            _processDataText();
        },

        processValidMsg: function() {
            _processValidMsg();
        },

        processDataOnload: function() {
            _processDataOnload();
        },

        processDataSubmit: function() {
            _processDataSubmit();
        },

        processDataOption: function(jsonCfg) {
            _processDataOption(jsonCfg);
        },

        processDataConfig: function(jsonCfg) {
            _processDataConfig(jsonCfg);
        },

        processDataStyle: function(jsonCfg) {
            _processDataStyle(jsonCfg);
        },

        processDataSwitch: function(jsonCfg) {
            _processDataSwitch(jsonCfg);
        },

        updateData: function(jsonCfg) {
            _processDataOption(jsonCfg);
            _processDataConfig(jsonCfg);
            _processDataStyle(jsonCfg);
            _processDataTable(jsonCfg);
            _processDataSwitch(jsonCfg);
        }
    }
}

var subfunlib = new function() {
    function _bgSubFilterCtr(type, val, subObj) {
        parent.currentPageInst.bgFilterCtr(type, val);
        if("hide" == type)
        {
            if(val)
            {
                $("." + subObj).show();
            }
            else
            {
                $("." + subObj).hide();
            }
        }
        if("fade" == type)
        {
            $("." + subObj).show();
            $("." + subObj).fadeOut(val);
        }
    }
    
    function  _updateIframe(leftObj, iframe_obj) {
        var lefth = 540;
        var righth = $("#" + iframe_obj, parent.document).contents().find("body").height();
        
        var h = (lefth > righth) ? lefth:righth;
        
        $("#" + iframe_obj, parent.document).height(h);
        $("." + leftObj, parent.document).height(h);
    }

    function _hTMLEnCode(str)
    {
        str = str.replace(/&/g, "&amp;");
        str = str.replace(/</g, "&lt;");
        str = str.replace(/>/g, "&gt;");
        str = str.replace(/ /g, "&nbsp;");
        str = str.replace(/\"/g, "&quot;");

        return str;
    }

    function _hTMLDeCode(str)
    {
         str = str.replace(/&amp;/g, "&");
         str = str.replace(/&lt;/g, "<");
         str = str.replace(/&gt;/g, ">");
         str = str.replace(/&nbsp;/g, " ");
         str = str.replace(/&quot;/g, "\"");

         return str;
    }

    return {
        bgSubFilterCtr: function(type, val, subObj) {
            _bgSubFilterCtr(type, val, subObj);
        },

        updateIframe: function(leftObj, iframe_obj) {
            _updateIframe(leftObj, iframe_obj);
        },

        HTMLEnCode: function(str) {
            return _hTMLEnCode(str);
        },

        HTMLDeCode: function(str) {
            return _hTMLDeCode(str);
        }
    }
}


var cfgHandler = new function() {
    var currentJsonCfg = null;

    function _setLoading(flag, msg) {
        if (isIframePage) {

            if (flag == -1) {

                window.top.onloadingHandler.errorTips(msg);
            } else if (flag == 0) {
                window.top.onloadingHandler.hide();
            } else if (flag == 1) {
                window.top.onloadingHandler.show();
            }
        }

    }

    function _getCurrentJsonCfg() {
        if (null == currentJsonCfg) {
            currentJsonCfg = jsonUtil.createJsonObject();
        }
        return currentJsonCfg;
    }

    function _getReqJson(cmdType) {
        return {
            "jsonCfg": "{'RPCMethod':'Post', 'Parameter':{'CmdType':'" + cmdType + "'}}"
        };
    }

	function _getReqJsonEx(cmdType,viewname) {
		return {
		"jsonCfg": "{'RPCMethod':'Post', 'Parameter':{'CmdType':'" + cmdType + "','viewname':'" + viewname + "'}}"
		};
	}

    function _formatPostData(postData) {
        return {
            "jsonCfg": "{\"RPCMethod\":\"Post\", \"Parameter\":" + jsonUtil.parseString(postData) + "}"
        };
    }

    function _proccessCallBack(jsonCfg, callback) {
        if (typeof(callback) != "undefined") {
            if (isFunction(callback)) {
                alert("Callback Function should be String!");
                return;

            } else {
                if (isFunction(currentPageInst[callback.replace("this.", "")])) {
                    currentPageInst[callback.replace("this.", "")](jsonCfg);
                } else {
                    alert("Callback Function is Undefined!");
                }
            }
        } else {
            if (isFunction(currentPageInst.updateCfgHook)) {
                currentPageInst.updateCfgHook(currentJsonCfg);
            }
        }
    }

    function _processGetCfg(jsonCfg, callback) {
        currentJsonCfg = jsonCfg;
        if (currentJsonCfg.Status == "0" || currentJsonCfg.Result == "0") {

            if (isFunction(currentPageInst.modifyGetJsonCfgHook)) {
                currentPageInst.modifyGetJsonCfgHook(currentJsonCfg);
            }

            dataTypeHandler.updateData(currentJsonCfg);
            _proccessCallBack(currentJsonCfg, callback);

            if (isFunction(currentPageInst.updateDataTypeHook)) {
                currentPageInst.updateDataTypeHook();
            }

            return true;
        } else {

            if (jsonUtil.isValid(dataTypeHandler["FailReason"])) {
                _setLoading(-1, dataTypeHandler["FailReason"])
            } else {
                _setLoading(-1, "");
            }

            return false;
        }
    }


    function _getCfg(cmd, cmdType, callback) {
        if (cmd == "" || cmd == "undefined") {
            return;
        }
        


        var req = _getReqJson(cmdType);
        $.post(noCache(cmd),
            req,
            function(jsonObj) {
                try {
                    if (_processGetCfg(jsonObj, callback)) {


                    }
                } catch (e) { /*_setLoading(-1, "getCfg exception!!")*/ }
            },
            "json"
        );
    }

	function _getCfgEx(cmd, cmdType, viewname, callback) {
        if (cmd == "" || cmd == "undefined") {
            return;
        }
        


        var req = _getReqJsonEx(cmdType,viewname);
        $.post(noCache(cmd),
            req,
            function(jsonObj) {
                try {
                    if (_processGetCfg(jsonObj, callback)) {


                    }
                } catch (e) { /*_setLoading(-1, "getCfg exception!!")*/ }
            },
            "json"
        );
    }

    function _setCfg(cmd, postData, callback) {
        if (cmd == "" || cmd == "undefined") {
            return;
        }

        try {
            if ("function" == typeof(eval(currentPageInst.updateSubInterval))) {
                currentPageInst.updateSubInterval();
            }
        } catch (e) {}

        try {
            if ("function" == typeof(eval(currentPageInst.updateInterval))) {
                currentPageInst.updateInterval();
            }
        } catch (e) {}

        $.post(noCache(cmd),
            _formatPostData(postData),
            function(jsonCfg) {
                try {

                    _proccessCallBack(jsonCfg, callback);
                } catch (e) {}
            },
            "json"
        );
    }

    return {
        getReqJson: function(cmdType) {
            return _getReqJson(cmdType);
        },
        getCurrentJsonCfg: function() {
            return _getCurrentJsonCfg();
        },

        getCfg: function(cmd, cmdType, callback) {
            _getCfg(cmd, cmdType, callback);
        },

		getCfgEx: function(cmd, cmdType, viewname, callback) {
            _getCfgEx(cmd, cmdType, viewname, callback);
        },

        debugGetCfg: function(jsonCfg, callback) {
            _processGetCfg(jsonCfg, callback);
        },

        setCfg: function(cmd, postData, callback) {
            _setCfg(cmd, postData, callback);
        }


    }
}


function noCache(url) {
    var delim = (url.indexOf("?") == -1) ? "?" : "&";
    return url + delim + "timeStamp=" + new Date().getTime();
}


var pmgressbarHandler = new function() {

    function _setBarContainer(_left, _top, _width, _height, _borderRadius) {
        $("#DIV_barContainer").css({
            "marginLeft": _left + "px",
            "marginTop": _top + "px",
            "width": _width + "px",
            "height": _height + "px",
            "border-radius": _borderRadius + "px"
        });
    }

    function _setBar(_bgcolor, _size, _color, _borderRadius) {

        $("#DIV_bar").css("line-height", $("#DIV_bar").height() + "px");

        $("#DIV_bar").css({
            "background": _bgcolor,
            "fontSize": _size,
            "color": _color,
            "border-radius": _borderRadius + "px"

        });

    }

    function _updateBar(_width) {

        $("#DIV_bar").animate({
            width: _width
        }, 50, function() {
            $("#DIV_bar").html(_width);
        });

    }

    return {

        setBarContainer: function(_left, _top, _width, _height, _borderRadius) {
            _setBarContainer(_left, _top, _width, _height, _borderRadius);
        },

        setBar: function(_bgcolor, _size, _color, _borderRadius) {
            _setBar(_bgcolor, _size, _color, _borderRadius);
        },

        updateBar: function(_width) {
            _updateBar(_width);
        }

    }
}

function isFunction(func) {
    try {
        if ("function" == typeof(eval(func))) {
            return true;
        } else {
            return false;
        }
    } catch (e) {
        return false
    }
}