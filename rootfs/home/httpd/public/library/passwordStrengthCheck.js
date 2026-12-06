

function CharMode(iN) {
    if (iN >= 48 && iN <= 57) //数字
        return 1;
    if (iN >= 65 && iN <= 90) //大写字母
        return 2;
    if (iN >= 97 && iN <= 122) //小写
        return 4;
    else
        return 8; //特殊字符
}


function bitTotal(num) {
    modes = 0;
    for (i = 0; i < 4; i++) {
        if (num & 1) modes++;
        num /= 2;
    }
    return modes;
}


function checkStrong(sPW) {
    if (sPW.length <= 4)
        return 0; //密码太短
    Modes = 0;
    for (i = 0; i < sPW.length; i++) {

        Modes |= CharMode(sPW.charCodeAt(i));
    }
    return bitTotal(Modes);
}


function pwStrength(pwd) {
    P_color = "";
    P_innerHtml = "";
    P_width = "0";
    L_color = "#FF0000";
    M_color = "#FF9900";
    H_color = "#33CC00";
    if (pwd == null || pwd == '') {
        P_width = "0";
    } else {
        S_level = checkStrong(pwd);
        switch (S_level) {
            case 0:
                P_width = "0";
            case 1:
                P_color = L_color;
                P_width = "33%";
                P_innerHtml = langJsonObj.weak;
                break;
            case 2:
                P_color = M_color;
                P_width = "66%";
                P_innerHtml = langJsonObj.medium;
                break;
            default:
                P_color = H_color;
                P_width = "100%";
                P_innerHtml = langJsonObj.strong;
        }
    }
    $("#pwdStrengthProgress").css("background", P_color);
    $("#pwdStrengthProgress").css("width", P_width);
    $("#pwdStrengthProgress").html(P_innerHtml);
}