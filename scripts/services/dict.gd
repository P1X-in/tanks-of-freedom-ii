class_name DictUtil
extends Node


func map_bool(dict: Dictionary) -> Dictionary[String, bool]:
	var output: Dictionary[String, bool] = {}
	for key: String in dict:
		output[key] = dict[key]
	return output


func map_variant(dict: Dictionary) -> Dictionary[String, Variant]:
	var output: Dictionary[String, Variant] = {}
	for key: String in dict:
		output[key] = dict[key]
	return output


func map_string(dict: Dictionary) -> Dictionary[String, String]:
	var output: Dictionary[String, String] = {}
	for key: String in dict:
		output[key] = dict[key]
	return output


func map_dict(dict: Dictionary) -> Dictionary[String, Dictionary]:
	var output: Dictionary[String, Dictionary] = {}
	for key: String in dict:
		output[key] = dict[key]
	return output


func map_array(dict: Dictionary) -> Dictionary[String, Array]:
	var output: Dictionary[String, Array] = {}
	for key: String in dict:
		output[key] = dict[key]
	return output


func map_int(dict: Dictionary) -> Dictionary[String, int]:
	var output: Dictionary[String, int] = {}
	for key: String in dict:
		output[key] = dict[key]
	return output


func arr_int(arr: Array) -> Array[int]:
	var output: Array[int]
	for val: int in arr:
		output.append(val)
	return output


func arr_float(arr: Array) -> Array[float]:
	var output: Array[float]
	for val: float in arr:
		output.append(val)
	return output


func arr_str(arr: Array) -> Array[String]:
	var output: Array[String]
	for val: String in arr:
		output.append(val)
	return output


func arr_dict(arr: Array) -> Array[Dictionary]:
	var output: Array[Dictionary]
	for val: Dictionary in arr:
		output.append(val)
	return output


func arr_arr(arr: Array) -> Array[Array]:
	var output: Array[Array]
	for val: Array in arr:
		output.append(val)
	return output


func mapi_variant(dict: Dictionary) -> Dictionary[int, Variant]:
	var output: Dictionary[int, Variant] = {}
	for key: int in dict:
		output[key] = dict[key]
	return output


func mapi_dict(dict: Dictionary) -> Dictionary[int, Dictionary]:
	var output: Dictionary[int, Dictionary] = {}
	for key: int in dict:
		output[key] = dict[key]
	return output
