
jQuery.validator.addMethod("isValidIpAddr", function(value, element) {
	return this.optional(element) || isValidIpAddress(value);
}, "请输入正确的IP地址");

jQuery.validator.addMethod("isValidSubnetMask", function(value, element) {
	return this.optional(element) || isValidSubnetMask(value);
}, "请输入正确的子网掩码");

function isValidIpAddress(address) {
	var i = 0;

	if (isValidIpAddress6(address) == true)
		return true;

	if (address == '0.0.0.0' ||
		address == '127.0.0.1' ||
		address == '255.255.255.255')
		return false;

	addrParts = address.split('.');
	if (addrParts.length != 4) return false;
	for (i = 0; i < 4; i++) {
		if (isNaN(addrParts[i]) || addrParts[i] == "")
			return false;
		num = parseInt(addrParts[i]);
		if (isNaN(num) || num < 0 || num > 255)
			return false;
	}

	var exp = /^(\d{1,2}|1\d\d|2[0-4]\d|25[0-5])\.(\d{1,2}|1\d\d|2[0-4]\d|25[0-5])\.(\d{1,2}|1\d\d|2[0-4]\d|25[0-5])\.(\d{1,2}|1\d\d|2[0-4]\d|25[0-5])$/;
	var reg = address.match(exp);

	if (reg == null)
		return false;

	if (parseInt(addrParts[0]) < 1 || parseInt(addrParts[0]) > 223)
		return false;

	if (parseInt(addrParts[3]) < 1 || parseInt(addrParts[3]) >= 255)
		return false;

	return true;
}

function isValidIpAddress6(address) {

	var regular = /^[fF]{2}/i;
	var r = regular.exec(address)

	if (r) {
		return false;
	}



	var regular = /^([0-9a-f]{1,4}:){7}[0-9a-f]{1,4}$/i;
	var r = regular.exec(address)

	if (r) {
		return true;
	}

	if (address == "::") {
		return true;
	}


	regular = /^(([0-9a-f]{1,4}:){1,6})((:[0-9a-f]{1,4}){1,6})$/i;
	r = regular.exec(address);

	if (r) {
		var c = cLength(address);
		if (c <= 7 && c > 0) {
			return true;
		}
	}


	regular = /^([0-9a-f]{1,4}:){1,7}:$/i;
	r = regular.exec(address);

	if (r) {
		return true;
	}


	regular = /^:(:[0-9a-f]{1,4}){1,7}$/i;
	r = regular.exec(address);

	if (r) {
		return true;
	}


	regular = /^([0-9a-f]{1,4}:){6}(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/i;
	r = regular.exec(address);

	if (r) {
		if (r[2] <= 255 && r[3] <= 255 && r[4] <= 255 && r[5] <= 255)
			return true;
	}


	regular = /^([0-9a-f]{1,4}:){1,5}:(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/i;
	r = regular.exec(address);

	if (r) {
		if (r[2] <= 255 && r[3] <= 255 && r[4] <= 255 && r[5] <= 255)
			return true;
	}


	regular = /^::(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/i;
	r = regular.exec(address);

	if (r) {
		if (r[1] <= 255 && r[2] <= 255 && r[3] <= 255 && r[4] <= 255)
			return true;
	}

	return false;
}


function isValidSubnetMask(mask) {
	var i = 0,
		num = 0;
	var zeroBitPos = 0,
		oneBitPos = 0;
	var zeroBitExisted = false;

	if (mask == '0.0.0.0')
		return false;

	maskParts = mask.split('.');
	if (maskParts.length != 4) return false;
	for (i = 0; i < 4; i++) {
		if (isNaN(maskParts[i]) == true)
			return false;
		num = parseInt(maskParts[i]);
		if (num < 0 || num > 255)
			return false;
		if (zeroBitExisted == true && num != 0)
			return false;
		zeroBitPos = getLeftMostZeroBitPos(num);
		oneBitPos = getRightMostOneBitPos(num);
		if (zeroBitPos < oneBitPos)
			return false;
		if (zeroBitPos < 8)
			zeroBitExisted = true;
	}
	return true;
}

function getLeftMostZeroBitPos(num) {
	var i = 0;
	var numArr = [128, 64, 32, 16, 8, 4, 2, 1];

	for (i = 0; i < numArr.length; i++)
		if ((num & numArr[i]) == 0)
			return i;

	return numArr.length;
}

function getRightMostOneBitPos(num) {
	var i = 0;
	var numArr = [1, 2, 4, 8, 16, 32, 64, 128];

	for (i = 0; i < numArr.length; i++)
		if (((num & numArr[i]) >> i) == 1)
			return (numArr.length - i - 1);

	return -1;
}