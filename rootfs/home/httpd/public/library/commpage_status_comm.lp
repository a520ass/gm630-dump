<script type="text/javascript">
/*引入能力宏定义文件，目前此文件用到的能力宏：WEB_UTF8_REALBYTE*/
#include <pdt_zxic_config.h>


/********************************************************************
Description:  string format, 
Example:
        var ErrorStr = "now, it's {0} clock";
        var paraStr = "eight";
        ErrorStr.format(paraStr);
        ===> ErrorStr = "now, it's eight clock"
Changes:
********************************************************************/
String.prototype.format = function(args) {
    var result = this;
    if (arguments.length > 0) 
    {    
        for (var i = 0; i < arguments.length; i++) 
        {
            if (arguments[i] != undefined) {
                var reg = new RegExp("({[" + i + "]})", "g");
                result = result.replace(reg, arguments[i]);
            }
        }

    }
    return result;
}

/********************************************************************
Description:  show/hide related RowDiv
Input:'action'-show: show related RowDiv, and remove 'PostIgnore' 
              class of sub-widget
              -hide: hide related RowDiv, and add 'PostIgnore' 
              class of sub-widget
Changes:
********************************************************************/
function showOrHideRowDiv(action, RowDiv)
{
    var subWidget = RowDiv.find("*[id!='']")
    if ( action  == "show" )
    {
        RowDiv.showIt(true);  
        subWidget.removeClass("PostIgnore");      
    }
    else /*hide*/
    {
        RowDiv.showIt(false);
        subWidget.addClass("PostIgnore");
    }
}
/********************************************************************
Description:  stripping the last colon of str
Changes:
********************************************************************/
function colonStripping(str)
{
    var colonLocation = str.indexOf(":");
    if ( colonLocation != -1 )
    {
        return str.substring(0, colonLocation);
    }
    return str;
}


/********************************************************************
Description:  show or hide html widget
Changes:
********************************************************************/
jQuery.fn.showIt = function(show) {
    if (show) 
    {
        $(this).css("display", "");
    }
    else 
    {
        $(this).css("display", "none");
    }
}

/********************************************************************
Description:  based on suffix, clone template, the id&name of clone 
              will add the suffix of ":+index"
********************************************************************/
jQuery.fn.cloneWithSuffix = function(suffix, splitter) {
    var source = $(this);
    var clone = source.clone(true);
    
    /*modify the IDs of the clone rule*/
    clone.attr("id", clone.attr("id")+"_"+suffix);
    
    /* if splitter is not passed, use : */
    if ( undefined == splitter )
    {
        splitter = ":";
    }
    
    /*all elements which id is not empty*/
    var idElems = clone.find("*[id!='']");
    idElems.each(function(){
        var idEle = $(this);
        var oldID = idEle.attr("id");
        if (oldID != undefined)
        {
            var newID = oldID + splitter + suffix;
            idEle.attr("id", newID);
        }
        
        var oldName = idEle.attr("name");
        if (oldName != undefined)
        {
            var newName = oldName + splitter + suffix;
            idEle.attr("name", newName);
        }
    });
    
    /*modify the 'for' content of label*/
    labelForElems = clone.find("label");
    labelForElems.each(function(){
        var labelForEle = $(this);
        var oldFor = labelForEle.attr("for");
        if (oldFor != undefined)
        {
            var newFor = oldFor + splitter + suffix;
            labelForEle.attr("for", newFor);
        }          
    });
    
    /*for instant check*/
    clone.trigger("applyPromptCheckJSON", [clone]);
    return clone;
}

/********************************************************************
Description:  bind click-event on sceneTip
Changes:
********************************************************************/
function initial_sceneTip()
{
    $(".sceneTip_container").each(function(){
        $(this).hide();
    }); 

    $(".sceneTipLink").each(function(){
        var sceneTipLinkContent = $(this).children();
        sceneTipLinkContent.unbind( "click" );
        
        sceneTipLinkContent.click(function(event){
            event.preventDefault();
            $(this).parent().next().slideToggle("normal");
        });
    }); 

        
    $(".sceneTip_close").each(function(){
        var sceneTip_closeLink = $(this).children();
        sceneTip_closeLink.unbind( "click" );
        
        sceneTip_closeLink.click(function(){
            $(this).parent().parent().slideUp("normal");
        });
    });
}

/********************************************************************
Description:  show succHint, and disappear automatically 
              after 2 seconds
Changes:
********************************************************************/
function succHintShow(template)
{
    var PostFeedbackOBJ = $(".succHint",template);
    PostFeedbackOBJ.fadeIn(1000);
    window.setTimeout(
        function() { 
            PostFeedbackOBJ.fadeOut(1000);
            PostFeedbackOBJ.hide();
        },
        2000
    );
}  

/********************************************************************
Description:  show waiting image, and do ajax get, 
              if succeed, hide waiting image and call success_func;
              if failure, hide waiting image and call error_func;
Changes:
********************************************************************/
jQuery.fn.dataTransfer = function(URL, transferType, success_func, error_func, IfShowWaitTip, async, dataType){
    if ( !URL || URL == "" )
    {
        consoleLog("[dataTransfer]URL is illegal!");
        return;
    }
    
    /*initial incoming parameters*/
    var IfShowWaitTipTmp = IfShowWaitTip;
    if ( IfShowWaitTipTmp == undefined )
    {
        IfShowWaitTipTmp = true;
    }
    var asyncTemp = async;
    if ( asyncTemp == undefined )
    {
        asyncTemp = true;
    }
    if ( !dataType )
    {
        var dataType = "xml";
    }
        
    if ( IfShowWaitTipTmp == true )
    {
        /*show waiting...*/
        showWaitTip(true);
    }

    var Head = $(this);
    $.ajax({
        url:URL,
        type: transferType,
        dataType: dataType, 
        timeout: 30000, 
        async: asyncTemp,
        cache:false,
        error: function(){
            /*ajax error handle*/
            if ($.isFunction(error_func))
            {
                /*run user defined error handler*/
                error_func();
            }
            else
            {
                /*run error handler by default, that is, show error hint in
                'externErrorHint' class div */
                if (Head != undefined)
                {
                    var ajaxTransferFailHint = "&?public_076;";
                    var externErrorHint = $(".externErrorHint",Head);
                    if ( externErrorHint != undefined )
                    {
                        $("span",externErrorHint).text(ajaxTransferFailHint);
                        externErrorHint.showIt(true); 
                    }
                }
                showWaitTip(false);
            }
        },
        success: function(xml){
            /*ajax succ handle*/
            success_func(xml);
            if ( IfShowWaitTipTmp == true )
            {
                showWaitTip(false);
            }
        }
    });
}

/********************************************************************
Description:  下拉框赋值
Changes:
********************************************************************/
function SetSelectValue(SelectElem, data)
{
    $("option[class='_optExpHandle']", SelectElem).remove();
    var findOption = 0;

    $("option", SelectElem).removeAttr("selected");
    
    $("option", SelectElem).each(function(){
        var OptionObj = $(this);
        if ( OptionObj.val() == data ) /*find it*/
        {
            findOption = 1
            OptionObj.attr("selected","selected");
            return false;
        }
    });
    /*no find,so add it*/
    if ( findOption == 0 )
    {
        SelectElem.append("<option value='"+ data
                   + "' title='&?public_141;' class='_optExpHandle'>" 
                   + "&?public_141;" + "</option>");
        $("option[value='"+data+"']",SelectElem).attr("selected","selected");
    }
}



/********************************************************************
Description:  based on type of widget, fill in the data
Changes:
********************************************************************/
jQuery.fn.fillDataByType = function(data){
    var Elems = $(this);
    if (Elems.is("input"))
    {
        switch (Elems.attr("type"))
        {
            case "hidden":
            {
                Elems.attr("value", data);
                if (Elems.attr("_LuQUID_splitMACID") != undefined)
                {
                    var splitMACID = Elems.attr("_LuQUID_splitMACID");
                    Elems.FillIPorMacDataBySplit(splitMACID, ":", 6);
                }
                else if (Elems.attr("_LuQUID_splitIPID") != undefined)
                {
                    var splitIPID = Elems.attr("_LuQUID_splitIPID");
                    Elems.FillIPorMacDataBySplit(splitIPID, ".", 4);
                }
                break;
            }
            case "text":
            case "password":
            {
                Elems.attr("value", data);
                if (typeof(Elems.attr("title")) != "undefined")
                {
                    Elems.attr("title", data);
                }
                break;
            }
            case "checkbox":
            {
                if( 1 == data )
                {
                    Elems.attr("checked", true);
                }
                else
                {
                    Elems.attr("checked", false);
                }
                Elems.attr("value",data); 
                break;
            }
            default:
            {
                break;
            }
        }
    }
    else if (Elems.is("span"))
    {
        Elems.text(data);
        if (typeof(Elems.attr("title")) != "undefined")
        {
            Elems.attr("title", data);
        }
    }
    else if (Elems.is("a"))
    {
        Elems.text(data);
        Elems.attr("href",data);
    }
    else if (Elems.is("select"))
    {
        SetSelectValue(Elems, data);     
    }
    else if (Elems.is("textarea"))
    {
        Elems.attr("value", data);
    }
    else if (Elems.is("label"))
    {
        Elems.text(data);
    }
    else if (Elems.is("div"))/*radio handle*/
    {
        var radioObj = $("input[type=radio]", Elems);
        
        radioObj.each(function(){
            var thisObj = $(this);
            if (thisObj.attr("value") == data)
            {
                thisObj.attr("checked", "checked");
            }
            else
            {
                thisObj.removeAttr("checked"); 
            }
        });
    }
    else /*default: like div,p,h1 and so on*/
    {
        
    }     
}

/********************************************************************
Description:  based on xml,OBJID,suffix,make sure what widget should 
              be filled(according to the ParaName value of xml determined 
              instance) and what value should fill(according to the 
              ParaValue value of xml determined instance)
********************************************************************/
jQuery.fn.fillDataByOBJID = function(xml, OBJIDs, Clone, suffix, splitter){
    /* if splitter is not passed, use : */
    if ( undefined == splitter )
    {
        splitter = ":";
    }

    for (var i=0; i<OBJIDs.length; i++)
    {
        /* 支持 OBJ_XX_ID:0 格式，设计适用XML中有多个OBJ_XX_ID情况。
         例如 query_list 入参非IGD，为另外一个OBJ_XX_ID query_list出来的ID。*/
        var OBJID = OBJIDs[i];
        var OBJIDSplit = OBJID.split(":");
        var OBJIDIndex = 0;
        var isSplitterExist = 0;
        if ( OBJIDSplit.length == 2 )
        {
            OBJID = OBJIDSplit[0];
            OBJIDIndex = parseInt(OBJIDSplit[1]);
            isSplitterExist = 1;
        }

        var OBJs = $(xml).find(OBJID);
        /* OBJ如果不存在，则跳过此OBJ */
        if ( OBJs.length == 0 )
        {
            continue;
        }
        
        /* 定位OBJ_XX_ID对象 */
        var OBJ;
        if ( OBJIDIndex < OBJs.length )
        {
            OBJ = OBJs.get(OBJIDIndex);
        }
        /* XML中没有第 OBJIDIndex 个OBJ_XX_ID */
        else
        {
            continue;
        }

        var instances;
        /* 如果有后缀，则查找对应OBJ的instances，否则查找所有OBJ的instances */
        if ( 1 == isSplitterExist )
        {
            instances = $("Instance", OBJ);
        }
        else
        {
            instances = $("Instance", OBJs);   
        }

        /* 如果后缀越界，则跳过此OBJ */
        if ( instances.length <= suffix 
            || suffix < 0 )
        {
            consoleLog("suffix off normal upper!!");
            continue;
        }

        var InstOBJ = instances.eq(suffix);
        InstOBJ.find("ParaName").each(function(){
            var ParaName = $(this).text();
            var ParaValue = $(this).next().text();
            /* 多实例情况，ID匹配以 ParaName: 开头 */
            var Elems = $("[id^='"+ParaName+splitter+"']", Clone);
            if ( Elems.length == 0 )
            {
                /* 单实例情况ID全匹配ParaName */
                Elems = $("#"+ParaName, Clone);
            }
            
            if ( Elems.length > 0 )
            {
                if ( Elems.length > 1 )
                {
                    consoleLog("this ele id is duplicate[" +Elems.attr("id")+ "]");
                }
                Elems.fillDataByType(ParaValue);
            }
            else
            {
                if ( "_InstID" != ParaName )
                {
                    consoleLog("XML ParaName("+ParaName+") cannot map to HTML "
                        + "by fillDataByType, so it may be useless, "
                        + "web security require deleting it!");
                }
            }
        });
    }
}

/********************************************************************
Description:  based on RuleNum and xml data, clone template and fill 
              data into news!
Changes:
********************************************************************/
jQuery.fn.createPageDataByClone = function(RuleNum,DataOBJID,xml,fillDataByCustom){
    var Head = $(this);
    var HeadID = Head.attr("id");
    var TemplateOBJ = $("#template_"+HeadID , Head);
    
    /*save ruleNum into "_InstNum"*/
    $("#_InstNum", Head).attr("value",RuleNum);
    
    for (var i=0; i<RuleNum; i++)
    {
        /*now, based on xml data, clone template & fill data in html*/
        var clone = TemplateOBJ.cloneWithSuffix(i);
        TemplateOBJ.before(clone);                
        clone.fillDataByOBJID(xml ,DataOBJID, clone, i);
        
        /*make sure if function exists*/
        if ( $.isFunction(fillDataByCustom) )
        {
            fillDataByCustom(i,clone);  
        }
        else
        {
            clone.trigger("fillDataByCustom",[i,clone]);
        }
          
        clone.showIt(true);
    }
}

/********************************************************************
Description:  pmapi error handle
Changes:
********************************************************************/
jQuery.fn.hasError = function(xml, location){
    var ContentContainer = $(this);
    var pmapiErrorContainer;

    var errStr = $("IF_ERRORSTR", $(xml));
    var errParam = $("IF_ERRORPARAM", $(xml));
    if (errStr.length <= 0 || errParam.length <= 0)
    {
        consoleLog("[hasError:]cannot find IF_ERRORSTR or IF_ERRORPARAM");
        return;
    }

    if (!location)
    {
      location = "errorHint";
    }
    
    if (location == "externErrorHint")
    {
        pmapiErrorContainer = $(".externErrorHint",ContentContainer);
    }
    else
    {
        pmapiErrorContainer = $("."+location,ContentContainer);
    }
    
    var ErrorString = $("IF_ERRORSTR", $(xml)).text();
    var ErrorParam = $("IF_ERRORPARAM", $(xml)).text();

    if ( ErrorString == "SUCC" )/*no error*/
    {
        pmapiErrorContainer.showIt(false);  
        return 0;
    }
    /*not login yet,so redirect to login page*/
    else if ( ErrorString == "SessionTimeout" )
    {
        window.location.href = "/";
        return 1;
    }
    else/*has error*/
    {
        /*******show pmapi error design*******************
        two factor: ErrorString, ErrorParam;
        if ( ErrorParam is not succ )
        {
            if ( find related param widget )
            {
                show 101 + param widget;
            }
            else
            {
                show 101+ "参数";
            }            
        }
        else
        {
            if (ErrorString == "FAIL")
            {
                show 001;
            }
            else
            {
                show ErrorString;
            }
        }        
        */
        
        var pmapiErrorContainerHtml = "";
        var paraString = "";

        if ( ErrorParam != "SUCC")/*know which para is wrong*/
        {
            var LabelFindResult = 0;
            ErrorString = "&?cmret_101;"
            /*multi-inst, the params will attach ":" suffix*/
            var paraLabel = ContentContainer.find("label[for^='"+ErrorParam+"\\:']");
            if ( paraLabel.length <= 0 )
            {
                paraLabel = ContentContainer.find("label[for='"+ErrorParam+"']");
            }
                        
            if ( paraLabel.length > 0 )
            {
                /*即时校验会生成一个label，其中的for也为参数id，需要过滤*/
                paraLabel.each(function(){
                    var labelTmp = $(this);
                    if ( !labelTmp.hasClass("error"))
                    {
                        paraString = labelTmp.text();
                        LabelFindResult = 1;
                        return false;
                    }
                });                
            }
            
            if ( LabelFindResult == 0 )
            {                
                ErrorString = "&?cmret_001;";
            }
            pmapiErrorContainerHtml = ErrorString.format(paraString);
        } 
        else
        {
            if ( "FAIL" == ErrorString
              || "&?cmret_101;" == ErrorString )
            {
                 ErrorString = "&?cmret_001;";
            }
            pmapiErrorContainerHtml = ErrorString;
        }
    
        $("span",pmapiErrorContainer).text(pmapiErrorContainerHtml);
        pmapiErrorContainer.showIt(true); 
        return 1;
    }
}

/********************************************************************
Description:  judge whether post elements's value or not,
              if post element has class 'PostIgnore', won't post its 
              value to server.
Changes:
********************************************************************/
jQuery.fn.ShouldPostIgnore = function(){
    if($(this).hasClass("PostIgnore"))
    {
        return true;
    }
    return false;
}

/********************************************************************
Description:  initial post data!
              based on the value of widget in form, create postdata 
              which is used for ajax post
Changes:
********************************************************************/
jQuery.fn.InitialPostData = function(actionType){
    var AND = "&";
    var template = $(this);
    var PostData = "IF_ACTION=" + actionType;

    /* 支持input控件值提交 */
    var formInputContent = template.find("input,select");
    formInputContent.each(function(key){
        var Elems = $(this);
        if ( Elems.ShouldPostIgnore() )
        {
            /*ignore this element & continue*/
            return true;
        }
        
        /*get the real id of element*/
        var ElemsID = Elems.attr("id");
        /*when the widget is radio, replace name value with ID value*/
        if ( Elems.attr("type") == "radio" )
        {
            if ( Elems.is(':checked') )
            {
                ElemsID = Elems.attr("name");
            }
            else
            {
                return true;
            }
        }   
        var ElemsMainID = colonStripping(ElemsID);
        var ElemsValue = "";
        
        /* input element post */     
        if ( Elems.is("input") )
        {            
            switch (Elems.attr("type"))
            {
                case "hidden":
                {
                    if (Elems.attr("_LuQUID_splitMACID") != undefined)
                    {
                        var splitMACID = Elems.attr("_LuQUID_splitMACID");
                        Elems.FillIPorMacDataCombination(splitMACID, ":", 6);
                    }
                    else if (Elems.attr("_LuQUID_splitIPID") != undefined)
                    {
                        var splitIPID = Elems.attr("_LuQUID_splitIPID");
                        Elems.FillIPorMacDataCombination(splitIPID, ".", 4);
                    }                  
                    ElemsValue = Elems.attr("value");
                    break;
                }
                case "text":
                case "password":
                case "radio":
                {
                    ElemsValue = Elems.attr("value");
                    break;
                }
                case "checkbox":
                {
                    if( Elems.attr('checked')=="checked"
                     || Elems.attr('checked')==true ) /*for compatible IE7*/
                    {
                        ElemsValue = 1;
                    }
                    else
                    {
                        ElemsValue = 0;
                    }
                    break;
                }
                default:
                {
                    break;
                }
            }
        }
        /* select element post */
        else if ( Elems.is("select") )
        {
            ElemsValue = Elems.val();          
        }
        else
        {
            consoleLog("when create post data, find not support elements type!!");
        }
        
        var NameValueJson = {
            "ElemsMainID": ElemsMainID,
            "ElemsValue": ElemsValue
        };
        /*PostDataChangeByCustom event is reserved for user,
        if post data doesn't need to change, just ignore this!*/
        template.trigger("PostDataChangeByCustom",[NameValueJson,template]);
                     
        /* URL字符需要转义(encodeURIComponent)，否则对于%字符会被丢弃。
        !@#$%12345 -> !%40%23%24%2512345 */
        var RealElemsValue = encodeURIComponent(NameValueJson.ElemsValue);

        PostData += AND + ElemsMainID + "=" + RealElemsValue;  
    });

    return PostData;
}

/********************************************************************
Description:  initial refresh button
Changes:
********************************************************************/
function RefreshClickHandle(Head)
{
    /* refresh button ini*/ 
    $(".Btn_refresh", Head).each(function(){
        $(this).unbind("click");
        $(this).bind("click", function(){
            var buttonOBJ = $(this);
            
            /*if button has class 'disableBtn/disableLongBtn', won't
            do click event*/
            if (buttonOBJ.hasClass("disableBtn")
              ||buttonOBJ.hasClass("disableLongBtn"))
            {
                return;
            }
            var HeadID = Head.attr("id");
            /*for refreshing, should delete former ones*/
            Head.find("[id^='template_"+HeadID+"_']").each(function(){
                $(this).remove();
            });
            var ServerAddr = $("address span", Head).text();
            Head.dataTransfer(ServerAddr, 
                              "GET", 
                              Head.succfunction, 
                              Head.failfunction,
                              undefined,
                              true);
        });
    })  

}
/********************************************************************
Description:  绑定密码控件的onFocus事件
Changes:
********************************************************************/
function initial_special_password(Head)
{
    $(".SpecialPassword", Head).each(function(){
        $(this).mouseup( function(){
            if(this.focused){
                this.focused=false;
                return false;
            }
        });
    });
    
    $(".SpecialPassword", Head).each(function(){
        $(this).focus( function(){
            this.select();
            this.focused=true;
        });
    });
}

/********************************************************************
Description:  initial button which will cause ajax post
              e.g. apply, cancel, delete...
Changes:
********************************************************************/
function initial_button(buttonType, Head, IfShowWaitTip)
{
    if ( !Head )
    {
        consoleLog("incoming para:Head is not defined!");
        return;
    }
    var buttonClass = "";
    var eventHandler = "";
    if ( buttonType == "Apply" )
    {
        buttonClass = "Btn_apply";
        eventHandler = "fillDataByApplyResult";
    }
    else if ( buttonType == "Cancel" )
    {
        buttonClass = "Btn_cancel";
        eventHandler = "fillDataByCancelResult";
    }
    else if ( buttonType == "Delete" )
    {
        buttonClass = "Btn_delete";
        eventHandler = "fillDataByDeleteResult";
    }
    else
    {
        /*reserved for future*/
    }
    
    /* based on buttonType, initial button*/ 
    $("."+buttonClass, Head).each(function(){ 
        $(this).unbind("click");
        $(this).bind("click",function(event){
            var buttonOBJ = $(this);
            
            /*if button has class 'disableBtn/disableLongBtn', won't
            do click event*/
            if (buttonOBJ.hasClass("disableBtn")
              ||buttonOBJ.hasClass("disableLongBtn"))
            {
                return;
            }
            var Head = buttonOBJ.parents(".HeadDIV");
            var template = buttonOBJ.parents("[id^='template']");
            var ActionBeforePostResult = {result: "Process"}; 

            /*******************************************************
            /**           make sure if post or not                **
            ********************************************************/ 
            /* form表单校验 */
            if ( buttonType == "Apply" )
            {
                var formOBJ = $(".form_content", template);
                if ( formOBJ.length > 0 && false == formOBJ.valid() )
                {
                    /* 表单校验不通过，则不发起ajax提交 */
                    return;
                }
                else
                {
                    /* 对所有为校验规则包括integer的控件值，去除前导零。
                        避免后台报错，数据格式与回显一致，减少数据传输 */
                    var formObj = $(".form_content", template);
                    var txtInputObjs = $("input[type='text']", formObj);
                    txtInputObjs.each(function(){
                        var obj = $(this);
                        var rules = obj.rules();
                        if (rules.integer)
                        {
                            var intStr = obj.val();
                            var sign, digits;
                            if ( intStr.charAt(0) == '-' )
                            {
                                sign = "-";
                                digits = intStr.substring(1);
                            }
                            else
                            {
                                sign = "";
                                digits = intStr;
                            }
                            /* strip preOrder Zeros */
                            while(digits.charAt(0) == '0' && digits.length > 1)
                            {
                                digits = digits.substring(1);
                            }
                            intStr = sign + digits;
                            obj.val(intStr);
                        }
                    });
                }
            
                /* IP/MAC组合框整段值校验 */
                var IPMACCheckResult = {result: "checkOK"};
                template.trigger("wholeIPorMACCheck",[template,IPMACCheckResult]);
                if (IPMACCheckResult.result != "checkOK")
                {
                    return;
                }
            }

            /*user defined event,for end button process, useless now!!!!!*/
            template.trigger("ActionBeforePostByCustom",[template,ActionBeforePostResult]);
            if (ActionBeforePostResult.result != "Process")
            {
                return;
            }
            
            var ThisInstID = $("[id^='_InstID']",template).attr("value");

            /*when this is new Inst(the _InstID is -1), button is 'cancel/delete',
            no needs to post, just remove it from html*/
            if ( ThisInstID == -1 
              && (buttonType == "Cancel" || buttonType == "Delete") )
            {
                template.remove();
                return;
            }
            /* do ajax post */
            var ServerAddr = $("address span", Head).text();
            var IfShowWaitTipTmp = IfShowWaitTip; 
            if ( IfShowWaitTipTmp == undefined )
            {
                IfShowWaitTipTmp = true;
            }
            dataPost(buttonType, eventHandler, ServerAddr, template, undefined, IfShowWaitTipTmp);
        });
    });
}

/********************************************************************
Description:  do ajax post, if succeed, call PostSuccHandler;
              note: if PostData is defined, It will be posted.
              otherwise, this function will call "InitialPostData" 
              to create PostData.
Changes:
********************************************************************/
function dataPost(actionType, PostSuccHandler, ServerAddr, template, PostData, IfShowWaitTip, asyncFlag)
{ 
    var IfShowWaitTipTmp = IfShowWaitTip;
    if ( IfShowWaitTipTmp == undefined )
    {
        IfShowWaitTipTmp = true;
    }
    if (asyncFlag == undefined)
    {
        asyncFlag = true;
    }
    /*******************************************************
    /**           NOW!! prepare for POST                  **
    ********************************************************/
    var PostDataTmp = "";
    if (PostData == undefined)
    {            
        /*before generate post data, user can change hidden input 
        value directly*/
        template.trigger("hiddenValueChangeByCustom",[template, actionType]);
    
        PostDataTmp = template.InitialPostData(actionType);
    }
    else
    {
        PostDataTmp = PostData;
    }

    /* post时增加token，防csrf攻击 */
    PostDataTmp += "&_VENUS_TOKEN="+_VENUS_tmpToken;
    
    if ( IfShowWaitTipTmp == true )
    {      
        showWaitTip(true);
    }

    /*******************************************************
    /**                    POSTING...                     **
    ********************************************************/
    $.ajax({   
        url:ServerAddr,
        type: 'POST', 
        data: PostDataTmp, 
        dataType: 'xml',
        async: asyncFlag, 
        timeout: 30000,
        cache:false,
        error: function(){
            /*ajax error handle, show error in 'errorHint' class wedget,
            and if the configure area is fold, unfold it*/
            var ajaxPostFailHint = "&?public_076;";
            var errorContainer = $(".errorHint",template);
            var changeArea = $(".ChangeArea",template);
            var collapsibleInst = $(".collapsibleInst",template);
            if ( errorContainer != undefined )
            {
                $("span", errorContainer).text(ajaxPostFailHint);
                errorContainer.showIt(true);
                if ( changeArea != undefined )
                {
                    changeArea.showIt(true);
                }
                if ( collapsibleInst != undefined )
                {
                    collapsibleInst.addClass("instNameExp");
                }
                template.showIt(true);
            }
            showWaitTip(false);
        },
        success: function(xml){
            /*ajax succ handle*/
            template.trigger(PostSuccHandler,[xml,template]);
            
             if (template.hasError(xml,"_noExist") == 0)
             {
                 /* 设置password为空 */
                 $(".SpecialPassword", template).each(function(i)
                 {
                     $(this).attr("value", "						");
                 });
             }
            var formObj = $(".form_content", template);
            var errObjs = $(".errorLabelWraper > .error", formObj);
            errObjs.attr("style", "display:none");
            
            if ( IfShowWaitTipTmp == true )
            {
                showWaitTip(false);
            }            
        }   
    });
}

/********************************************************************
Description:  聚焦并选中某个可编辑的input元素。
Changes:
********************************************************************/
function focusAndSelectInput(jqObj)
{
    var disValue = jqObj.attr("disabled");
     
    if (disValue != "disabled" && disValue != true)
    {
        jqObj.focus();
        jqObj.select();
    }
}

/********************************************************************
Description:  IP/MAC input控件的输入的自动向后跳转
Changes:
********************************************************************/
function FocusAutoJump(obj,value,e)
{
    var objJQ = $(obj);
    var objId = colonStripping(obj.id);
    var objParent = objJQ.parent();
    var valLen = value.length;
    
    var idKeyword = objId.replace(/\d+$/,"");/*id除了后缀，不能带数字！！*/
    var curIndex = objId.match(/\d+$/);
    var nextIndex = parseInt(curIndex, 10) + 1;
    var nextID = idKeyword + nextIndex;
    var nextOBJ = $("[id^='"+nextID+"']",objParent);
    var prevIndex = parseInt(curIndex, 10);
    if (prevIndex > 0)
    {
        prevIndex = prevIndex - 1;
    }
    var prevID = idKeyword + prevIndex;
    var prevOBJ = $("[id^='"+prevID+"']",objParent);
    
    var keynum;
    if(window.event) /* IE */
    {
        keynum = e.keyCode;
    }
    else if(e.which) /* Netscape/Firefox/Opera */
    {
        keynum = e.which;
    }

    /*when input "." in the IP input box, jump to next input widget*/
    var temp = value.substring(valLen-1, valLen);
    if(("."==temp) && (objJQ.attr("class").indexOf("ip") != -1) && (0 != valLen))
    {
        objJQ.attr("value", value.substring(0, valLen-1))
        if("."!=value)
        {
            focusAndSelectInput(nextOBJ);
        }
    }

    /*when input length is up to maxLength, jump to next input widget*/
    if (valLen == obj.maxLength)
    {
        /* nextOBJ not exist */
        if ( nextOBJ.length <= 0 )
        {
            return;
        }
        
        /*需要排除的键：
        tab键--不去除则可能跳两格；
        shift键--不去除则无法使用shift+tab键回跳一格；
        退格键--当处于字符串前时，按此键也跳后一格，与预期不符；
        方向键和home/end/del键--一般用于在框内操作，此处也排除。*/
        /*子框即时校验未通过，则不允许自动跳转。*/
        if (9 != keynum && 16 != keynum && 35 != keynum && 36 != keynum && 
           37 != keynum && 38 != keynum && 39 != keynum && 40 != keynum && 
           46 != keynum && 8 != keynum && objJQ.valid() == 1)
        {
            focusAndSelectInput(nextOBJ);
        }
    }
    /* 当内容为空时，按左方向键跳转到上一个子框。*/
    else if (valLen == 0 && 37 == keynum)
    {
       /* prevOBJ not exist */
        if (prevOBJ.length <= 0)
        {
            return;
        }
        focusAndSelectInput(prevOBJ);
    }
    else
    {
        return;
    }
}

/********************************************************************
Description:  当子框为空时，按退格键回跳到上一个子框并清空其内容。
              需绑定在onkeydown事件，若绑定在onkeyup上则会既删除又
              回跳到上一个子框。
Changes:
********************************************************************/
function autoJumpBack(obj,value,e)
{
    var objJQ = $(obj);
    var objId = colonStripping(obj.id);
    var objParent = objJQ.parent();
    var valLen = value.length;
    
    var idKeyword = objId.replace(/\d+$/,"");/*id除了后缀，不能带数字！！*/
    var curIndex = objId.match(/\d+$/);
    var prevIndex = parseInt(curIndex, 10);
    if (prevIndex > 0)
    {
        prevIndex = prevIndex - 1;
    }
    var prevID = idKeyword + prevIndex;
    var prevOBJ = $("[id^='"+prevID+"']",objParent);
    
    var keynum;
    if(window.event) /* IE */
    {
        keynum = e.keyCode;
    }
    else if(e.which) /* Netscape/Firefox/Opera */
    {
        keynum = e.which;
    }
    
    if (8 == keynum && valLen == 0)
    {
        /* prevOBJ not exist */
        if ( prevOBJ.length <= 0 )
        {
            return;
        }

        focusAndSelectInput(prevOBJ);
    }
}

/********************************************************************
Description:  based on IP or MAC value, split it, and filling into 
              sub-IP/sub-MAC widget
Changes:
********************************************************************/
jQuery.fn.FillIPorMacDataBySplit = function(subid,Delimiter,length) {
    var IPOBJ = $(this);
    if ( IPOBJ.length == 0 )
    {
        return;
    }  
    var containerOBJ = IPOBJ.parents("[id^='template_']");
    var value = IPOBJ.attr("value");
    if ( !value )
    {
        return
    }
    var temp= value.split(Delimiter);
    if (length != temp.length)
    {
        return;
    }
    for(var i=0; i<length; i++)
    {
        var fillOBJ = $("[id^='"+subid+i+"']",containerOBJ);
        
        fillOBJ.attr("value",temp[i]);
    }
}


/********************************************************************
Description:  based on sub-IP or sub-MAC value, combine it, and filling 
              into IP/MAC hidden widget
Changes:
********************************************************************/
jQuery.fn.FillIPorMacDataCombination = function(subid,Delimiter,length) {
    var IPOBJ = $(this);
    if ( IPOBJ.length == 0 )
    {
        return;
    }    
    var containerOBJ = IPOBJ.parents("[id^='template_']");
    var temp = "";
    for(var i=0; i<length; i++)
    {
        var tempObj = $("[id^='"+subid+i+"']",containerOBJ);
        if(0!=i)
        {
            temp += Delimiter;
        }
        var tempValue = tempObj.attr("value");
        if ( !tempValue )
        {
            tempValue = "";
        }
        temp += tempValue;
        /*减少post表单项数目*/
        tempObj.addClass("PostIgnore");
    }
    IPOBJ.attr("value",temp);
    return temp;
}

/********************************************************************
Description:  用于在提交之前对IP、MAC组合框的整段值进行校验。
              通过在子页面绑定wholeIPorMACCheck事件触发。
              注：里面调用的checkWholeIPv4和checkWholeMac在jquery_validate_extjs.lp
              文件里。 
Changes:
********************************************************************/
jQuery.fn.checkIPorMACbyApply = function(checkIPorMACObj, template, IPMACCheckResult){
    var breakFlag = 0;
    
    $.each(checkIPorMACObj, function(key, value){
        /* 一旦发生校验失败，则跳出循环，不再继续校验剩余项。*/
        if (breakFlag != 0)
        {
            return false;
        }
        
        /* 对隐藏项不校验。*/
        if ($("[id^='sub_"+key+"']",template).is(":visible") != true)
        {
            return true;
        }
        
        /* 定位配置项名称 */
        var labelId = value.labelId;
        var paraName = "";
        var paraNameObj = template.find("label[for^='"+labelId+"\\:']");
        if ( paraNameObj.length <= 0 )
        {
            paraNameObj = template.find("label[for='"+labelId+"']");
        }
        
        if ( paraNameObj.length > 0 )
        {
            /*即时校验会生成一个label，其中的for也为参数id，需要过滤*/
            paraNameObj.each(function(){
                var labelTmp = $(this);
                if (labelTmp.hasClass("error"))
                {
                    return true;
                }
                paraName = labelTmp.text();
                return false;
            });
        }
        
        /*根据元素类型（IP还是MAC）分别进行校验*/
        var elementType = value.eleType;
        if (elementType == "IP")
        {
            var IPObj = $("[id^='"+key+"']",template);
            IPObj.FillIPorMacDataCombination("sub_"+key, ".", 4);
            var ipValue = IPObj.attr("value");
            
            if (value.rules != undefined)
            {
                $.each(value.rules, function(k, v){
                    /* 进行IP校验：*/
                    var ipRet = checkWholeIPv4(k, v, ipValue);
                    /* 校验结果处理：*/
                    if (ipRet[0] == false)
                    {
                        var errMsg = getMsgofWholeMACIPCheck(ipRet, value, ipValue, paraName);
                        
                        /* 显示报错信息，并且跳出循环：*/
                        $(".errorHint",template).show();
                        $(".errorHint span",template).text(errMsg);
                        IPMACCheckResult.result = "checkFail";
                        breakFlag = 1;
                        
                        return false;
                    }
                    else
                    {
                        $(".errorHint",template).hide();
                    }
                });
            }
        }
        else if (elementType == "MAC")
        {
            var MACObj = $("[id^='"+key+"']",template);
            MACObj.FillIPorMacDataCombination("sub_"+key, ":", 6);
            var macValue = MACObj.attr("value");
            
            if (value.rules != undefined)
            {
                $.each(value.rules, function(k, v){
                    /* 进行MAC校验：*/
                    var macRet = checkWholeMac(k, v, macValue);
                    
                    /* 校验结果处理：*/
                    if (macRet[0] == false)
                    {
                        var errMsg = getMsgofWholeMACIPCheck(macRet, value, macValue, paraName);
                        
                        /* 显示报错信息，并且跳出循环：*/
                        $(".errorHint",template).show();
                        $(".errorHint span",template).text(errMsg);
                        IPMACCheckResult.result = "checkFail";
                        breakFlag = 1;
                        
                        return false;
                    }
                    else
                    {
                        $(".errorHint",template).hide();
                    }
                });
            }
        }
        else
        {
            consoleLog("ElementType +'"+elementType+"' is not supported now!")
        }
    });
}

/********************************************************************
Description:  设置实时校验的输入JSON格式数据，包括rules和messages
Changes:
********************************************************************/
jQuery.fn.setPromptCheckJSON = function(checkJSONTempObj, template){
    var templateID = template.attr("id");
    var instIndex = templateID.match(/\d+$/);
    
    /* instance check JSON data */
    var checkJSONInstObj = {"groups":{}, "rules":{}, "messages":{}};
    
    /* add options to groups */
    if ( checkJSONTempObj.groups != undefined )
    {
        $.each(checkJSONTempObj.groups, function(key, value) {
            var valJSONStr = value;
            /* add suffix to every groups member 
                "groups": {
                    MACAddress: "sub_MACAddress0 sub_MACAddress1 sub_MACAddress2 
                                sub_MACAddress3 sub_MACAddress4 sub_MACAddress5"
                }
            */
            var idArr = value.split(" ");
            for ( var i=0; i<idArr.length; i++ )
            {
                idArr[i] += ":"+instIndex;
            }
            valJSONStr = idArr.join(" ");
            var parameterJSON = eval("({'"+key+":"+instIndex+"':'" + valJSONStr + "'})");
            $.extend(checkJSONInstObj.groups, parameterJSON);
        });
    }

    /* add options to inst rules */
    if ( checkJSONTempObj.rules != undefined )
    {
        $.each(checkJSONTempObj.rules, function(key, value) {
            var parameterJSON = {};
            parameterJSON[key + ":" + instIndex] = value;
            $.extend(checkJSONInstObj.rules, parameterJSON);
        });
    }
    /* add options to inst messages */
    if ( checkJSONTempObj.messages != undefined )
    {    
        $.each(checkJSONTempObj.messages, function(key, value) {
            var parameterJSON = {};
            parameterJSON[key + ":" + instIndex] = value;
            $.extend(checkJSONInstObj.messages, parameterJSON);
        });
    }
    var instForm = template.find("form");
    instForm.validate(checkJSONInstObj);
}

/********************************************************************
Description:  控制台log打印，兼容IE下直接调用console.log报错问题 
Changes:
********************************************************************/
function consoleLog(para)
{
    if (typeof window.console == "undefined") {
        window.console = {log: function() {}};
    }
    
    window.console.log( para );
}

/********************************************************************
Description:  根据短路径名 查询 此实例为OBJ下的实例序号
              应用场景：点击页面上apply或者cancel按钮，对页面上已有
              实例的ID，查询出index，进而使用fillDataByOBJ来更新页面数据。 
Changes:
********************************************************************/
function getInstIndexByPath(xml, OBJID, path)
{
    var OBJ = $(xml).find(OBJID);
    var instances = $("Instance", OBJ);
    var instIndex = -1;
    instances.each(function(i){
        var inst = $(this);
        inst.find("ParaName").each(function(){
            var ParaName = $(this).text();
            var ParaValue = $(this).next().text();
            if ( ParaName.match(/^_InstID/) != null 
                && ParaValue == path )
            {
                instIndex = i;
            }
        });
    });
    
    return instIndex;
}


/********************************************************************
Description:  对XML进行操作，支持get（ValueOrigin）与条件set（setAction）
SetAction的入参含义：
Input:        ParaNameSel：ParaName对象
              ParaValSel： ParaValue对象
              SelfVal：参数的值
Example:      ToOperParaArray例子如下：获取Result与Flag的在xml中的值，
              值放入“ValueOrigin”里，并对Result的值按照定义在“setAction”里
              的条件进行修改,如例，将值修改为Register。
            
              var ToOperParaArr = {
                  "Result" : {
                      ValueOrigin: "",
                      setAction: function(ParaNameSel, ParaValSel, SelfVal){
                          if(SelfVal != 0)
                          {
                              consoleLog("ParaValSelID="+ParaValSel.text());
                              ParaValSel.text("Register");
                          }
                      }
                  },
                  "Flag" : {
                      ValueOrigin: ""
                  }
              };
Changes:
********************************************************************/
function xmlParaInInstOperate(xml, OBJVal, InstIndex, ToOperParaArray)
{
    var OBJ = $(OBJVal, $(xml));
    var inst = $("Instance", OBJ).eq(InstIndex);
    
    inst.find("ParaName").each(function(){
        var ParaSelf = $(this);
        var ParaValSelf = $(this).next();
        var ParaName = ParaSelf.text();
        var ParaValue = ParaValSelf.text();
        
        for (var tmp in ToOperParaArray)
        {
            if( tmp == ParaName )
            {
                ToOperParaArray[tmp].ValueOrigin = ParaValue;
                if (ToOperParaArray[tmp].setAction)
                {
                    ToOperParaArray[tmp].setAction(ParaSelf, ParaValSelf, ParaValue);
                }
            }
        }
    });
}


/********************************************************************
Description:  此函数不建议使用，请使用xmlParaInInstOperate函数来替代
Changes:
********************************************************************/
function getParaValueInXML(xml, OBJID, InstIndex, paraNameIn)
{
    var paraValueOut = "N/A";

    var OBJ = $(xml).find(OBJID);
    var instances = $("Instance", OBJ);
    var inst = instances.eq(InstIndex);
    inst.find("ParaName").each(function(){
        var ParaName = $(this).text();
        var ParaValue = $(this).next().text();
        if ( ParaName == paraNameIn )
        {
            paraValueOut = ParaValue;
            return false;
        }
    });
    
    return paraValueOut;
}

/********************************************************************
Description:  为状态表格行着色。
Input：       tblClass--定位表格的css或id，现为".colorTbl"或".formTbl"，
                        如果用id则为"#id"格式;
              rowAttr--表格行的奇/偶属性，或者为"odd"或者为"even";
              Head--表格所在的父级元素
Changes:
********************************************************************/
function colorTblRow(tblClass, rowAttr, Head)
{
    $(tblClass+" .colorTblRow", Head).each(function(){
        var thisRow = $(this);
        thisRow.removeClass("colorRow");
    });

    /* 间隔着色，着色标识符初始化，
        如果奇数行着色，则第一个可见行就着色；
        如果偶数行着色，则第一个可见行不着色； */
    var shouldPainted = true;
    if ( rowAttr == "even" )
    {
        shouldPainted = true;
    }
    else
    {
        shouldPainted = false;
    }
    
    var allRows = $(tblClass+" .colorTblRow", Head);
    allRows.each(function(){
        var thisRow = $(this);
        /* 可见行——改用display属性值判断，以兼容区域未展开时所有行都不着色的问题。
        if ( true == thisDiv.is(":visible") )*/
        if ( thisRow.css("display") != "none" )
        {
            if ( true == shouldPainted )
            {
                thisRow.addClass("colorRow");
                shouldPainted = false;
            }
            else
            {
                shouldPainted = true;
            }
        }
    });
}

/********************************************************************
Description:  把长度大于4的字符串重组为以空格隔开的splitNum位一组的字符串。
              一般用于对动态提示内容里长数字进行处理，便于人眼阅读。
Input：       inStr--输入字符串；
              splitNum--指定每组字符位数；
Return：      outStr--返回经过重组的字符串。
Example:
              当输入inStr="0123456789",splitNum=3，
              则返回outStr="0 123 456 789"。
Changes:
********************************************************************/
function reformString(inStr, splitNum)
{
    var strLen = inStr.length;
    var outStr = "";
    var arr    = [];
    var start  = 0;
    var end    = 0;
    /*只对长度大于4的字符串进行重组*/
    if (strLen > 4)
    {
        /*确定第一个数组元素的终止位置*/
        var flag = strLen % splitNum;
        if (flag != 0)
        {
            end = flag;
        }
        else
        {
            end = start + splitNum;
        }
        /*把分割后的字符串缓存到数组arr*/
        for (var i=0; end <= strLen; i++)
        {
            arr[i] = inStr.slice(start, end);
            start  = end;
            end    = start + splitNum;
        }
        /*加入空格拼接字符串*/
        for (var j = 0; j < arr.length; j++)
        {
            outStr = outStr + arr[j] + " ";
        }
        outStr = outStr.slice(0, (outStr.length-1));
    }
    
    if (outStr == "")
    {
        outStr = inStr;
    }
    
    return outStr;
}

/********************************************************************
Description:  用于把“xxx秒”转换为“h 时 m 分 s 秒”的格式，一般用于状态页面的
              时间转换。
Input：       sec--以秒为单位的非负数字；
Return：      字符串“x 时 x 分 x 秒”（英文“x h x min x s”）
Changes:
********************************************************************/
function sec2HrMinSec(sec)
{
    /*由于空也会被parseInt(sec % 60)转为0，而此函数入参为空很有可能已发生错误，
    故加上打印提示！*/
    if (sec == "")
    {
        consoleLog("[sec2HrMinSec]sec is empty, please check if it's ok?! ");
    }
    var s, m, h;
    s = parseInt(sec % 60);
    m = parseInt(sec / 60, 10) % 60;
    h = parseInt(sec / 3600, 10);
    
    return (h + " &?public_011; " + m + " &?public_012; " + s + " &?public_013;");
}

/*based on referenceID, fill in the name value of 
collapsibleInst
*/
jQuery.fn.collapsibleInstTitleChange = function(referenceID) {
    var ContainerOBJ = $(this);
    var NameValue = $("[id^='"+referenceID+":']",ContainerOBJ).attr("value");
    var instNameObj = $(".collapsibleInst",ContainerOBJ);
    instNameObj.text(NameValue);
    instNameObj.attr("title", NameValue);
}


/********************************************************************
Description:  'allOn/allOff' handle
Changes:
********************************************************************/
function initialCtrlAllLink(containerOBJ) 
{
    var AllObj = $(".AllOn, .AllOff",containerOBJ);
    AllObj.unbind("click");
    AllObj.click(function(event){
        var AllCtlItme = $(this);
        var Head = AllCtlItme.parents(".HeadDIV");
        var Template = AllCtlItme.parents("[id^='template_']");
        var needCheck = 1;
        
        /*this variable is used for radio control*/
        var EleSelectValue;     

        if ( AllCtlItme.hasClass("AllOn") )
        {
            needCheck = 1;
            EleSelectValue = 1;
        }
        else if ( AllCtlItme.hasClass("AllOff") ) 
        {
            needCheck = 0;
            EleSelectValue = 0;
        }
        else
        {
            /*error handle*/
        }

        if ( AllCtlItme.attr("EleSelectValue") )
        {
            EleSelectValue = AllCtlItme.attr("EleSelectValue");
        }
                
        /*radio handle*/
        $(":radio",Template).each(function(){
            var RadioOBJ = $(this);

            if ( RadioOBJ.attr("value") == EleSelectValue )
            {
                RadioOBJ.attr("checked", "checked");
            }
            else
            {
                RadioOBJ.removeAttr("checked"); 
            }
        });
        
        /*checkbox handle*/
        $(":checkbox",Template).each(function(){
            var CheckboxOBJ = $(this);
            if ( needCheck == 1)
            {
                CheckboxOBJ.attr("checked", "true");
            }
            else
            {
                CheckboxOBJ.removeAttr("checked");
            }
        });        
    });
}



/********************************************************************
Description:  Apply action call back function
Changes:
********************************************************************/
function ActionByApplyResult(xml, template, TitleValueReferID)
{
    var isError = template.hasError(xml);
    if (isError == 0)/*no error*/
    {
        succHintShow(template);
        
        /*fill instID into _InstID hidden input*/        
        var _InstIDOBJ = $(xml).find("_InstID");
        if (_InstIDOBJ.length > 0)
        {
            $("[id^='_InstID']",template).attr("value", _InstIDOBJ.text());
        }
        
        if ( TitleValueReferID != undefined )
        {
            template.collapsibleInstTitleChange(TitleValueReferID);
        }
    }
    return isError;
}

/********************************************************************
Description:  Cancel action call back function
Changes:
********************************************************************/
function ActionByCancelResult(xml, template, OBJIDForFillData, TitleValueReferID)
{
    /*fill error hint*/
    var isError = template.hasError(xml);
    if ( isError == 0 )/*no error*/
    {
        template.fillDataByOBJID(xml, OBJIDForFillData, template, 0);
        if ( TitleValueReferID != undefined )
        {
            template.collapsibleInstTitleChange(TitleValueReferID);
        }       
    }
    else
    {
        $(".ChangeArea",template).showIt(true);
        $(".collapsibleInst",template).addClass("instNameExp");
    }
    return isError;
}

/********************************************************************
Description:  add one new inst rule
Changes:
********************************************************************/
function addInst(Head, InstNumOBJ)
{
    var HeadID = Head.attr("id");    
    var templateOBJ = $("#template_"+HeadID);

    templateOBJ.trigger("ActionBeforeAddInst",[templateOBJ]);
    
    var suffix = InstNumOBJ.attr("value");  
    /*do clone*/  
    var clone = templateOBJ.cloneWithSuffix(suffix);
    templateOBJ.before(clone);
    InstNumOBJ.attr("value",parseInt(suffix)+1);
    clone.showIt(true);
    $(".collapsibleInst",clone).addClass("instNameExp");
    $(".ChangeArea",clone).showIt(true); 
}

/********************************************************************
Description:  check whether needs to create one new inst
Changes:
********************************************************************/
function IfCreateInstChk(Head, InstNumOBJ, AddInstLink)
{    
    var ExistInst = 0;
    $("[id^='template_']",Head).each(function(){
        if ($(this).css("display") == "block")
        {
            ExistInst = 1;
            return false;
        }
    });
    if ( ExistInst == 0 
     && AddInstLink.length > 0 )
    {
        /*no inst exist and exist create link*/
        return true; 
    } 
    return false;
}

/********************************************************************
Description:  fold/unfold content container!!
              when unfold, if there is addInst link and no inst exists 
              now, one new inst template will be created and shown!!
Changes:
********************************************************************/
function collapBarAction(collapBar)
{ 
    var Head = collapBar.parents(".HeadDIV");
    var HeadID = Head.attr("id");
    var containerMainID = HeadID + "_container";
    var UnderControlContainer = $("#"+containerMainID, Head);

    /* for collapsibleBar in template,
        container and template ID has suffix, 
        such as sip media & supplemetary service, 
    */    
    var template = collapBar.parents("[id^='template_']");
    var selector = "[id^='"+ containerMainID +"']";
    var containerInTemp = $(selector, template);
    var containerLen = containerInTemp.length;
    if ( containerLen > 0 )
    {
        UnderControlContainer = containerInTemp;
    }

    /*fold/unfold content container!!*/
    if ( UnderControlContainer.is(":visible") )
    {
        UnderControlContainer.showIt(false);
        collapBar.removeClass("collapsibleBarExp");
    }
    else
    {
        UnderControlContainer.showIt(true);
        collapBar.addClass("collapsibleBarExp");
    }
    
    var InstNumOBJ = $("#_InstNum",Head);
    var AddInstLink = Head.find(".addInst");
        
    
    if ( IfCreateInstChk(Head, InstNumOBJ, AddInstLink) )
    {
        /*one new inst template will be created and shown!!*/
        addInst(Head, InstNumOBJ); 
    }
}

/********************************************************************
Description:  fold/unfold content container!!
              when unfold, if there is addInst link and no inst exists 
              now, one new inst template will be created and shown!!
              MeanWhile, if its content has never been got, should get 
              it firstly 
Changes:
********************************************************************/
function initial_collapBarWithDataTrans(Head)
{
    var UnderControlContainer = $("#"+ Head.attr("id") +"_container");
    UnderControlContainer.hide();
    
    $(".collapBarWithDataTrans",Head).click(function(event){
        event.preventDefault();
        var collapBar = $(this);
        if ( $("#DataHasBeenGot",Head).val() == 0 )
        {
            showWaitTip(true);
            setTimeout(function(){
                /*get xml data from server*/
                var ServerAddr = $("address span", Head).text(); 
                Head.dataTransfer(ServerAddr, 
                                  "GET", 
                                  Head.succfunction,
                                  undefined,
                                  undefined,
                                  false
                                  ); 
                $("#DataHasBeenGot",Head).val(1);
                collapBarAction(collapBar);
            }, 2);                    
        }
        else
        {
            collapBarAction(collapBar);  
        }
    });
}



/********************************************************************
Description:  fold/unfold content container!!
              when unfold, if there is addInst link and no inst exists now, 
              one new inst template will be created and shown!!
Changes:
********************************************************************/
function initial_CollapsibleBar()
{
    /*intiale the CollapsibleBar content of every page*/
    $(".collapsibleBar").each(function(){
        var HeadID = $(this).parents(".HeadDIV").attr("id");
        var UnderControlContainer = $("#"+ HeadID +"_container");
        UnderControlContainer.hide();
    }); 

    $(".collapsibleBar").each(function(){
        var collapsibleBar = $(this);
        collapsibleBar.click(function(event){
            event.preventDefault();
            var collapBar = $(this);
            collapBarAction(collapBar);
        });
    });
}


/********************************************************************
Description:  when clicking addInstLik,one new inst template will be 
              created and shown!!
Changes:
********************************************************************/
function initial_addInstLink()
{
    $(".addInst").each(function(event){
        var addInstOBJ = $(this);
        addInstOBJ.unbind("click");
        addInstOBJ.click(function(event){
            var Head = $(this).parents(".HeadDIV");
            var InstNumOBJ = $("#_InstNum",Head);
            addInst(Head, InstNumOBJ);
        });
    });
}

/*******************************************************************************
Description:  This link component is designed to assist filling MAC address.
    when link is clicked, one access devices list will show for user selecting.
    for example, add _LuQUID_SelAccessDevice row following MAC inputs:
    <div class="row">
        <label for="sub_ChildId0" class="cfgLabel w180">&?ParentCtrl_003;</label>
        <div class="right">
            ......
            <input class="mac" name="sub_ChildId5" type="text" maxlength="2" id="sub_ChildId5" value=""/>
            <a class="_LuQUID_SelAccessDevice" _LuQUID_Access_Mode="ALL">&?public_143;</a>
        </div>
    </div> 
    Note： 
    1- _LuQUID_Access_Mode is filter mode，including 
        ALL -- no filter， all devices will show
        ETH -- only show devices from ethernet line access
        WLAN -- only show devices from wlan access
*******************************************************************************/
function initial_QueryAccessDeviceLink()
{    
    /* 获取“从关联设备选择”链接对象， 
        如果WLAN AD宏关闭，则此组件不支持无线关联设备填充 */
    var linkSelector = "._LuQUID_SelAccessDevice";
#if !defined(CONFIG_ZXIC_WLAN_STAINFO)
    /* WLAN AD宏关闭，对于只查询无线下挂设备的链接，功能失效，需要删除。 */
    var wlanLinkSelector = linkSelector + "[_LuQUID_Access_Mode='WLAN']";
    $(wlanLinkSelector).remove();
    
    /* 更新链接选择器，排除只对WLAN的查询 */
    linkSelector += "[_LuQUID_Access_Mode!='WLAN']";
#endif
    var selDevLinks = $(linkSelector);
    
    /* 提升效率，无对象则后续代码不用走进去 */
    if ( selDevLinks.length == 0 )
    {
        return;
    }

#ifndef CONFIG_ZXICUS_ADEV_MGR
    /* 如果下挂设备功能被裁掉，“从关联设备选择”链接删除 */
    selDevLinks.remove();
#else
    /* 为“从关联设备选择”链接(开放子页面接口)添加设备列表区域HTML */
    selDevLinks.each(function(){
        var selDevLink = $(this);
        
        /* 修改a标签为block元素，使得其在MAC的下方显示 */
        selDevLink.css("display", "block");
        
        var rowObj = selDevLink.parents(".row").eq(0);
        
        /* 由于链接在“<div class="right">”中占一行显示，增大行高，
           但是链接所在right div为浮动元素，脱离文档流，
           需要在row“<div class="row">”闭合之前清除浮动，
           以保证row之后元素能够识别增大的行高。 */
        rowObj.append("<div class='clear'></div>");

        /* 找到第一个MAC段，取得其ID */
        var macID = rowObj.find(".mac").eq(0).attr("id");
        /* 如果macID带有后缀，则去掉后缀，例如 sub_xxx0:0 -> sub_xxx0 */
        var macIDStriped = colonStripping(macID);
        /* 从macIDStriped属性提取paraID, 例如 sub_xxx0 -> xxx */
        var paraID = macIDStriped.match(/^sub_(.+)\d$/)[1];
        
        var headID = selDevLink.parents(".HeadDIV").attr("id");
        /* 给设备列表DOM重要属性添加 suffix，
           paraID 区分同一区域中的不同MAC
           headID 区分不同功能区中同参数名的MAC */
        var suffix = ":"+paraID+":"+headID;
        
        /* 设备列表区域HTML */
        var devListHTML = ''
            + '<div class="_LuQUID_AccessDeviceList" name="_LuQUID_AccessDeviceInfo'+suffix+'" style="display:none;">'
                + '<input type="hidden" class="PostIgnore" id="_LuQUID_InstNum'+suffix+'" value="0">'
                + '<p id="_LuQUID_NoAccessDev'+suffix+'">&?public_145;</p>'
                + '<p id="_LuQUID_template_AccessDeviceInfo'+suffix+'" style="display:none">'
                    + '<label class="cfgLabel">&nbsp;</label>'
                    + '<input type="hidden" class="PostIgnore" id="_LuQUID_HostName'+suffix+'" value="">'
                    + '<input type="hidden" class="PostIgnore" id="_LuQUID_MACAddress'+suffix+'" value="">'
                    + '<input type="radio" class="PostIgnore" id="_LuQUID_AccessDeviceRadio'+suffix+'" name="_LuQUID_AccessDeviceRadio'+suffix+'" value=""/>'
                    + '<label for="_LuQUID_AccessDeviceRadio'+suffix+'">'
                        + '&?public_146;: [<span id="_LuQUID_StrHostName'+suffix+'">&?public_006;</span>]'
                        + '-&?public_010;: [<span id="_LuQUID_StrMACAddress'+suffix+'"></span>]'
                    + '</label>'
                + '</p>'
                + '<a class="_LuQUID_HideAccessDevice">&?public_144;</a>'
            + '</div>';
        
        var macObj = rowObj.find(".right");
        var devListObj = $(devListHTML).insertAfter(macObj);
        
        var labelObj = rowObj.find(".cfgLabel");
        var labelWidth = labelObj.css("width");
        devListObj.css("margin-left", labelWidth);
    });
    
    /* 为选择设备添加事件 */
    var devRadios = $("input[name^='_LuQUID_AccessDeviceRadio']");
    devRadios.click(function(event){
        var devRadio = $(this);  
        var templateSelector = "[id^='_LuQUID_template_AccessDeviceInfo']";
        var templateDev = devRadio.parents(templateSelector);  
        var devListObj = devRadio.parents("[name^='_LuQUID_AccessDeviceInfo']");
        var rowObj = devRadio.parents(".row").eq(0);
        
        /*其他的Radio按钮需要不选中的状态*/
        var deviceRadioSelector = "input[name^='_LuQUID_AccessDeviceRadio']";
        $(deviceRadioSelector, devListObj).removeAttr("checked");
        devRadio.attr("checked", "checked");
        
        var devMACObj = $("[id^='_LuQUID_MACAddress']", templateDev); 
        /* 找到第一个MAC段，取得其ID */
        var macID = rowObj.find(".mac").eq(0).attr("id");
        /* 如果macID带有后缀，则去掉后缀，例如 sub_xxx0:0 -> sub_xxx0 */
        var macIDStriped = colonStripping(macID);
        /* 从macIDStriped提取subID，例如 sub_xxx0 -> sub_xxx */
        var subID = macIDStriped.match(/^(sub_.+)\d$/)[1];
        
        devMACObj.FillIPorMacDataBySplit(subID, ":", 6);
        
        /* 填充完毕后，焦点落到最后一个sub MAC 输入框
            去除即时校验报错 */
        var lastSubMAC = rowObj.find(".mac").last();
        lastSubMAC.focus().blur();
    }); 
    
    /* 设备列表区域“隐藏”链接事件 */
    var hideDevLinks = $("._LuQUID_HideAccessDevice");
    hideDevLinks.unbind("click");
    hideDevLinks.click(function(event){
        event.preventDefault();
        var devListObj = $(this).parents("[name^='_LuQUID_AccessDeviceInfo']");
        devListObj.hide();         
    });  
    
    /* 获取设备列表 */
    selDevLinks.unbind("click");
    selDevLinks.click(function(event){
        event.preventDefault();
        
        var selDevLink = $(this);
        var rowObj = selDevLink.parents(".row");
        var devListObj = rowObj.find("[name^='_LuQUID_AccessDeviceInfo']");
        
        /* 已经点击过“从关联设备选择”链接，即设备列表区域已经展开，
            再次点击此链接，则隐藏设备列表区域 */
        if (devListObj.is(":visible"))         
        {
            devListObj.hide(); 
            return;
        }

        /*每次发起请求，需要清除原先的设备实例。
          selector为 以“_LuQUID_template_AccessDeviceInfo”开始 
          和 以 _数字结尾 的id */
        var InstNumBefore = $("[id^='_LuQUID_InstNum']", devListObj).val();
        for ( var i=0; i<InstNumBefore; i++ )
        {            
            /*每次发起请求，需要清除原先的template
              要求是以“_i”结尾，以“_LuQUID_template_AccessDeviceInfo”
              开始的id
            */
            var selector = "[id$='_"+i+"']"
                +"[id^='_LuQUID_template_AccessDeviceInfo']";
            $(selector, devListObj).remove();      
        }     

        devListObj.AccessDeviceXMLDealWith = function(xml){
            devListObj.hasError(xml,"externErrorHint");
    
            /*get the total number of inst*/
            var ACCESSDEVRuleOBJ = $(xml).find("OBJ_ACCESSDEV_ID");
            var RuleNum = $("Instance", ACCESSDEVRuleOBJ).length;
            
            var OBJID = ["OBJ_ACCESSDEV_ID"];           
            var templateSelector = "[id^='_LuQUID_template_AccessDeviceInfo']";
            var TemplateOBJ = $(templateSelector, devListObj);
            $("[id^='_LuQUID_InstNum']", devListObj).val(RuleNum);  
            
            /*当前无关联设备提示显示判断*/
            var NoAccessDevObj = $("[id^='_LuQUID_NoAccessDev']", devListObj);
            if (RuleNum == 0 )
            {
                NoAccessDevObj.show();                
            } 
            else
            {
                NoAccessDevObj.hide();
            } 
                        
            for (var i=0; i<RuleNum; i++)
            {
                /*now, based on xml data, clone template & fill data in html*/
                var clone = TemplateOBJ.cloneWithSuffix(i);
                TemplateOBJ.before(clone);                
                clone.fillDataByOBJID(xml, OBJID, clone, i);
                
                /* 显示主机名 */
                var HostNameStr = $("[id^='_LuQUID_HostName']", clone).val();
                if (HostNameStr == "")
                {
                    HostNameStr = "&?public_006;";
                }
                $("[id^='_LuQUID_StrHostName']", clone).text(HostNameStr);
                
                /* 显示MAC */
                var MACAddress = $("[id^='_LuQUID_MACAddress']", clone).val();
                $("[id^='_LuQUID_StrMACAddress']", clone).text(MACAddress);
                
                clone.show();                          
            }                                                                                      
            
            devListObj.show(); 
        };        


        var accessMode = selDevLink.attr("_LuQUID_Access_Mode")
        /* accessMode 可选值  */
        var AccessModeSet = 
        [
            "ETH",
#ifdef CONFIG_ZXIC_WLAN_STAINFO
            "WLAN",
#endif
            "ALL"
        ];

        /* accessMode 赋值不对，则打印提示，不让查询 */
        if ( -1 == $.inArray(accessMode, AccessModeSet) )
        {
            var devTypeList = AccessModeSet.join("/")
            consoleLog("_LuQUID_Access_Mode must be set as one of "+devTypeList);
            return ;
        }
        
        /*get xml data from server*/
        var ServerAddr = "/common_page/Query_AccessDevice_lua.lua?";
        ServerAddr += "DeveiceType="+accessMode;
        
        showWaitTip(true);
        devListObj.dataTransfer(ServerAddr, 
                              "GET", 
                              devListObj.AccessDeviceXMLDealWith,
                              undefined,
                              undefined,
                              false);         
    });
#endif
}

/********************************************************************
Description:  初始化时间选择器
Changes:
********************************************************************/
function InitTimeOption(start,end,ele,step)
{      
    var realNum = (end - start)/step;
    for(var i=0; i<realNum; i++)
    {        
        var tmp = i*step+start;
        var tmpText = tmp;
        if ( tmp < 10 )
        {
            tmpText = '0'+tmpText;
        }
        ele.append("<option value='"+tmp+"'>"+ tmpText +"</option>");
    }
}

/********************************************************************
Description:  initial TimeCtl widget
Changes:
********************************************************************/
function initial_TimeCtl()
{
    var TimeCtl = $("._LuQUID_TimeCtl");
    if ( TimeCtl.length <= 0 )
    {
        return;
    }
    var timeArr = {
        "group_HourStart" : [0, 24],
        "group_MinuteStart" : [0, 60],
        "group_HourEnd" : [0, 24],
        "group_MinuteEnd" : [0, 60]
    };

    for (var tmp in timeArr)
    {
        var timeEle = $("."+ tmp, TimeCtl);
        var start = timeArr[tmp][0];
        var end = timeArr[tmp][1];
        InitTimeOption(start, end, timeEle, 1);
        
    }
    /*初始化时间，默认为00：00～23:59*/
    $("option[value='23']",$(".group_HourEnd",TimeCtl)).attr("selected",
                                                          "selected");
    $("option[value='59']",$(".group_MinuteEnd",TimeCtl)).attr("selected",
                                                          "selected");
}

/********************************************************************
Description:  initial common widget event(click or change)of every page
Changes:
********************************************************************/
$(document).ready(function(){
    initial_sceneTip();
    initial_CollapsibleBar();
    initial_addInstLink();
    initial_QueryAccessDeviceLink();
    initial_TimeCtl();
    
    $(".HeadDIV").each(function(){
        var Head = $(this);
        var HeadID = Head.attr("id");
        var template = $("#template_"+HeadID,Head);
        
        /*initial form, this is to prevent the default enter action*/
        var formOBJ = $("form",Head);
        if ( ! formOBJ.attr("onsubmit") )
        {
            formOBJ.attr("onsubmit", "return false;");
        }
        var stopFormAutoSubmitStr = "<input type='text' id='_stopFormAutoSubmit'"
                                    +" value='' class='PostIgnore'" 
                                    +" style='display:none;'>";                               
        formOBJ.prepend(stopFormAutoSubmitStr);
        
        /*initial apply button*/
        initial_button("Apply", Head);
                        
        /*
        initial cancel button:
        the description:
        when new inst, click undo button, the whole template killed!!
        when modify inst, click undo button, the whole template fold!!
        */
        initial_button("Cancel", Head); 
        
        /*
        initial delete link:
        the description:
        Either way(in either case), the delete link always exists!!
        */
        initial_button("Delete", Head);
        
        /*initial AllOn & AllOff widget*/
        initialCtrlAllLink(Head);
        
        initial_special_password(Head);
        /*
        initial collapsibleInst:
        the description:
        fold/unfold template, when fold template, will call cancel;
        */
        var collapsibleInstObj = $(".collapsibleInst",template);
        collapsibleInstObj.unbind("click");
        collapsibleInstObj.click(function(event){
            var collapsibleInst = $(this);
            var template = collapsibleInst.parents("[id^='template_']");
            var ChangeArea = $(".ChangeArea",template);

            if ( ChangeArea.is(":hidden") )
            {
                ChangeArea.showIt(true);
                collapsibleInst.addClass("instNameExp");
            }
            else
            {
                ChangeArea.showIt(false);
                collapsibleInst.removeClass("instNameExp");
                $(".Btn_cancel",ChangeArea).click();
            }
        });
        
#ifdef CONFIG_ZXICUS_CTYPE_UTF8
        /*支持多语言后，由于UTF-8编码的字符其实际占用的字节不同，需要动态处理其
        长度范围。
        注:1）支持多语言的输入框，其动态提示span需使用css类utf8Compatible来识别。
           2）仅支持含2组数字的动态提示，例如"长度：0~32"会被正常转换长度，
           而“长度：0, 32~80”或“长度：8”这样的提示会被整个删除，即无动态提示。
        */
        $(".utf8Compatible", template).each(function(){
            var thisObj       = $(this);
            var dTip          = thisObj.text();
            /*把原始的动态提示分成数组，每个元素都是一个字符*/
            var dTipArr       = dTip.split("");
            var firstNum      = "";
            var secNum        = "";
            var firstNumStart = "";
            var firstNumEnd   = "";
            var secNumStart   = "";
            var secNumEnd     = "";
            /*Nums用于记录提示语中的数字组，数字组大于2时，整个动态提示会被删除*/
            var Nums          = 0;
            var newTip        = "";
            
            /*去除提示字符串里的空格*/
            dTipArr = $.grep(dTipArr, function(n,i){
                return n != " ";
            });
            dTip = dTipArr.join("");
            
            /*定位数字组在字符串中的下标。同时，多于2组数字时，整个提示会被删除*/
            for(var i=0; i<dTipArr.length; i++)
            {
                if (Nums > 2)
                {
                    thisObj.remove();
                    break;
                }
                
                /*是否digit。注，isNaN对" "也返回false，故有空格时需添加空格判断*/
                if (isNaN(dTipArr[i]) == false)
                {
                    /*定位第一组数字的起始位*/
                    if (firstNumStart == "")
                    {
                        firstNumStart = i;
                        firstNumEnd = parseInt(i)+1;
                        Nums += 1;
                    }
                    else
                    {
                        /*当第二组数字的起始位还未确定时，需要判断是第一组数字的
                        结束位还是第二组数字的起始位；如果已经确定，则直接判断是
                        否第二组数字的结束位*/
                        if (secNumStart == "")
                        {
                            /*如果此元素与第一组数字的结束位下标相等，说明第一组
                            数字还没有结束，否则就是第二组数字的起始位*/
                            if (firstNumEnd == i)
                            {
                                firstNumEnd = parseInt(i)+1;
                            }
                            else
                            {
                                secNumStart = i;
                                secNumEnd = parseInt(i)+1;
                                Nums += 1;
                            }
                        }
                        else
                        {
                            /*如果此元素与第二组数字的结束位下标相等，说明第二组
                            数字还没有结束，否则就是第三组数字的起始位*/
                            if (secNumEnd == i)
                            {
                                secNumEnd = parseInt(i)+1;
                            }
                            else
                            {
                                Nums = 3;
                            }
                        }
                    }
                }
            }
            
            /*对数字组按UTF-8实际所占字节数进行转换，并重新生成转换后的动态提示；
            对于不是2个数字组的情况，删除动态提示。*/
            if (firstNumStart != "" && secNumStart != "")
            {
                firstNum = dTip.slice(firstNumStart, firstNumEnd);
                secNum = dTip.slice(secNumStart, secNumEnd);
                newTip = dTip.slice(0, firstNumStart)+" ";
                
                if (parseInt(secNum) < WEB_UTF8_REALBYTE)
                {
                    /*这种情况无法转换成utf-8，故在页面加载时alert爆出来
                    让开发人员知晓，需修改该配置项的长度*/
                    var prevObjId = thisObj.prev().attr("id");
                    alert("Element[id='"+prevObjId+"']'s length range ["+ firstNum+","+secNum+"] will be invalid after utf-8 transforming!");
                }
                else
                {
                    firstNum = Math.ceil(parseInt(firstNum) / WEB_UTF8_REALBYTE);
                    secNum = Math.floor(parseInt(secNum) / WEB_UTF8_REALBYTE);
                    /*以下if判断用于规避如下情况：
                      设规则为[4,5]且WEB_UTF8_REALBYTE==3，此时出现提示为“2~1”！
                      或规则为[5,6]且WEB_UTF8_REALBYTE==3，此时出现提示为“2~2”！
                    */
                    if (firstNum < secNum)
                    {
                        /*当数字大于4位时，分割为3位一组，便于人眼阅读*/
                        firstNum=reformString(firstNum.toString(), 3);
                        secNum=reformString(secNum.toString(), 3);
                        newTip += firstNum + " ~ " + secNum;;
                    }
                    else if (firstNum == secNum)
                    {
                        secNum=reformString(secNum.toString(), 3);
                        newTip += secNum;
                    }
                    else
                    {
                        /*这种情况无法转换成utf-8，故在页面加载时alert爆出来
                        让开发人员知晓，需修改该配置项的长度*/
                        var prevObjId = thisObj.prev().attr("id");
                        alert("Element[id='"+prevObjId+"']'s length range ["+firstNum+","+secNum+"] is invalid after utf-8 transforming!");
                    }
                }
            }
            else
            {
                thisObj.remove();
            }
            
            if (newTip != "")
            {
                thisObj.text(newTip);
            }
        });
#endif

        /*为text、password输入框绑定动态提示事件*/
        $("input[type='text'],input[type='password']", template).focus(function(){
            var thisObj = $(this);
            var msg = thisObj.next("span").text();
            
            if (msg != "")
            {
                var pos = thisObj.offset();
                var objWidth = thisObj.width();
                var dhtml = "<div id='dynamicTip'><div id='dTip_l'></div>"
                          + "<div id='dTip_m'>"
                          + msg
                          + "</div><div id='dTip_r'></div></div>";
                var dtObj = $(dhtml).css({top:(pos.top-33)+'px',left:(pos.left+objWidth+8)+'px'});
                dtObj.appendTo('body').fadeIn(400);
                thisObj.blur(function(){
                    dtObj.fadeOut(100, function(){$(this).remove()});
                });
            }
        });
        
        /* 为IP、MAC组合框绑定自动跳转事件。 */
        $("input[class='ip'],input[class='mac']", template).each(function(){
            var InputOBJ = $(this);
            /* 增加校验类 
            if ( InputOBJ.hasClass("ip") )
            {
                InputOBJ.addClass("ipSepCheck");
            }
            else
            {
                * 非ip，即mac *
                InputOBJ.addClass("macSepCheck");
            }*/
            
            InputOBJ.unbind("keydown");
            InputOBJ.unbind("keyup");
            InputOBJ.keydown(function(event){
               autoJumpBack(this,this.value,event);
            });
            InputOBJ.keyup(function(event){
               FocusAutoJump(this,this.value,event);
            });
        });
        
        /*
        initial instSwitch:
        the description:
        when template is fold, take effect in time!!
        when template is unfold, take effect after click "apply";
        */
        $(".instSwitch input",template).each(function(){
            var InputOBJ = $(this);
            if (InputOBJ.attr("type") == "radio")
            {
                InputOBJ.unbind("change");
                InputOBJ.change(function(event){
                    var template = $(this).parents("[id^='template_']");
                    var ChangeArea = $(".ChangeArea",template);
                    var _InstIDValue = template.find("[id^='_InstID']").attr("value");
                    if ( ChangeArea.is(":hidden") 
                       && _InstIDValue != "-1" )/*take effect instantly*/
                    {
                        var ServerAddr = template.parents(".HeadDIV").find("address span").text();
                        var instSwitchName = colonStripping(InputOBJ.attr("name"));
                        var instSwitchValue = InputOBJ.attr("value");
                        
                        var PostData = "IF_ACTION=Apply"+"&"
                                     + instSwitchName+"="+instSwitchValue+"&"
                                     + "_InstID=" + _InstIDValue;
                        var actionType = "InstSwitch";
                        var PostSuccHandler = "fillDataByInstSwitchResult";
                        dataPost(actionType, PostSuccHandler, ServerAddr, template, PostData);
                    }
                });
            }
        });
        
        /*InstSwitch event(ajax post) callback function*/
        template.unbind("fillDataByInstSwitchResult");
        template.bind("fillDataByInstSwitchResult", function(event,xml, template){
            /*fill error hint*/
            if ( template.hasError(xml) == 0 )/*no error*/
            {
                return;
            }
                    
            $(".ChangeArea",template).showIt(true);
            $(".collapsibleInst",template).addClass("instNameExp");       
        });
        
        /*delete event(ajax post) callback function*/
        template.unbind("fillDataByDeleteResult");
        template.bind("fillDataByDeleteResult", function(event,xml, template){
            /*fill error hint*/
            if ( template.hasError(xml) == 0 )/*no error*/
            {
                template.remove();
            }
            else
            {
                $(".ChangeArea",template).showIt(true);
            }
        });
        
    });
});

</script>