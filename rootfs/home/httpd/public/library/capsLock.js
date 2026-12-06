(function ($) {
    $.fn.extend({
        capsLockTip: function (divTipID) {
            return this.each(function () {


                var ins = new $.CapsLockTip($(this));
                $(this).data(this.id, ins);
            });
        }
    });




    $.CapsLockTip = function (___target) {

        this.target = ___target;
        var _this = this;

        $(document).ready(function () {

            if(null == $.fn.capsLockTip.divTip){
                $("body").append("<div class='CLS_capsLockTips' style='display:none;' data-text='capsLocked'>[您的键盘处于大写锁定状态！]</div>");
                $.fn.capsLockTip.divTip = $(".CLS_capsLockTips");
            }
            dataTypeHandler.processDataText(); /*refresh dataText*/

            _this.target.bind("keypress", function (_event) {
                var e = _event || window.event;
                var kc = e.keyCode || e.which;
                var isShift = e.shiftKey || (kc == 16) || false;
                $.fn.capsLockTip.capsLockActived = false;
                if ((kc >= 65 && kc <= 90 && !isShift) || (kc >= 97 && kc <= 122 && isShift))
                    $.fn.capsLockTip.capsLockActived = true;
                _this.showTips($.fn.capsLockTip.capsLockActived);
            });

            _this.target.bind("keydown", function (_event) {
                var e = _event || window.event;
                var kc = e.keyCode || e.which;
                if (kc == 20 && null != $.fn.capsLockTip.capsLockActived){
                    $.fn.capsLockTip.capsLockActived = !$.fn.capsLockTip.capsLockActived;
                    _this.showTips($.fn.capsLockTip.capsLockActived);
                }
            });

            _this.target.bind("focus", function (_event) {
                if (null != $.fn.capsLockTip.capsLockActived)
                    _this.showTips($.fn.capsLockTip.capsLockActived);
            });

            _this.target.bind("blur", function (_event) {
                $.fn.capsLockTip.capsLockActived = null;
                _this.showTips(false);
            });
        });


        this.showTips = function (display) {
            if (display) {
                var offset = _this.target.offset();
                $.fn.capsLockTip.divTip.css("left", offset.left + "px");
                $.fn.capsLockTip.divTip.css("top", offset.top+ _this.target[0].offsetHeight + "px");
                $.fn.capsLockTip.divTip.show();
            }
            else {
                $.fn.capsLockTip.divTip.hide();
            }
        }




        $.fn.capsLockTip.divTip = null;

        $.fn.capsLockTip.capsLockActived = null;
    };
})(jQuery);