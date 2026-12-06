var jsonUtil = new function() {

		function _createJsonObject(str) {
			if (typeof(str) == "undefined") {
				return {};
			} else {
				try {
					return $.parseJSON(str);
				} catch (e) {
					return null;
				}
			}
		}

		function _createJsonArray(str) {
			if (typeof(str) == "undefined") {
				return (new Array());
			} else {
				try {
					return $.parseJSON(str);
				} catch (e) {
					return null;
				}
			}
		}

		function _getJsonVal(jsonObj, key) {
			var reg = /^(\w+)\[(\d+)\]$/;
			var re = key.match(reg);
			if (null == re) {
				if (typeof(jsonObj[key]) != "undefined") {
					return jsonObj[key];
				}
			} else {
				var arrayKey = re[1];
				var idx = parseInt(re[2]);
				if (typeof(jsonObj[arrayKey][idx]) != "undefined") {
					return jsonObj[arrayKey][idx];
				}
			}
		}

		function _getJsonCreateIfNotExit(jsonObj, key) {
			var reg = /^(\w+)\[(\d+)\]$/;
			var re = key.match(reg);
			if (null == re) {
				if (typeof(jsonObj[key]) != "undefined") {
					return jsonObj[key];
				}
				else
				{
					jsonObj[key]="";
					return jsonObj[key];
				}
			} else {
				var arrayKey = re[1];
				var idx = parseInt(re[2]);
				if (typeof(jsonObj[arrayKey][idx]) != "undefined") {
					return jsonObj[arrayKey][idx];
				}
				else
				{
					jsonObj[arrayKey][idx] = "";
					return jsonObj[arrayKey][idx];
				}
			}
		}

		function _getByPath(jsonObj, path) {

			var jsonVal = jsonObj;
			var pathArray = path.split(".");
			for (i = 0; i < pathArray.length; i++) {
				if (null != jsonVal) {
					jsonVal = _getJsonVal(jsonVal, pathArray[i]);
				}
			}

			return jsonVal;
		}

		function _setByPath(jsonObj, path, val) {
			var jsonTmp = jsonObj;
			var pathArray = path.split(".");
			for (i = 0; i < pathArray.length-1; i++) {
				if (null != jsonTmp) {
					jsonTmp = _getJsonCreateIfNotExit(jsonTmp, pathArray[i]);
				}
			}
			jsonTmp[pathArray[pathArray.length-1]] = val;

		}

		function _setById(jsonObj, id)
		{
			var qObj = $("#"+id);
			var dataCfgPath = qObj.attr("data-config");
			var dataCfgObj = _createJsonObject(dataCfgPath);
			var path = "";
			if (dataCfgObj) {
				path = dataCfgObj.conf;
			} else {
				path = dataCfgPath;
			}
			_setByPath(jsonObj, path, qObj.val());
		}

		function _remove(jsonArr, startIdx, num) {
			if (typeof(num) == 'undefined') {
				num = 1;
			}
			return jsonArr.splice(startIdx, num);
		}

		return {

			createJsonObject: function(str) {
				return _createJsonObject(str);
			},
			parseString: function(jsonObj) {
				return JSON.stringify(jsonObj);
			},
			put: function(jsonObj, key, val) {
				jsonObj[key] = val;
			},
			getString: function(jsonObj, key) {
				return JSON.stringify(jsonObj[key]);
			},
			get: function(jsonObj, key) {
				return jsonObj[key];
			},

			createJsonArray: function(str) {
				return _createJsonArray(str);
			},
			push: function(jsonArr, val) {
				jsonArr.push(val);
			},
			modify: function(jsonArr, idx, val) {
				jsonArr[idx] = val;
			},
			remove: function(jsonArr, startIdx, num) {
				return _remove(jsonArr, startIdx, num);
			},
			getByPath: function(jsonObj, path) {
				return _getByPath(jsonObj, path);
			},
			setByPath: function(jsonObj, path, val){
				return _setByPath(jsonObj, path, val);
			},
			setById: function(jsonObj, id){
				return _setById(jsonObj, id);
			},

			isValid: function(jsonVal) {
				return !(typeof(jsonVal) == "undefined");
			}
		}
	}