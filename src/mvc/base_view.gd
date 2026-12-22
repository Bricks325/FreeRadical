@abstract
extends Node
class_name BaseView
## 视图基类。
##
## [BaseView] 是 MVC 架构中的视图层，负责显示数据和响应用户交互。


## 是否有刷新视图请求。
var _has_refresh_requested: bool = false


## 刷新视图时调用的回调方法。
@abstract
func on_refresh(model: BaseModel) -> void


## 刷新视图。
func refresh(model: BaseModel) -> void:
	on_refresh(model)


## 请求刷新视图。
func request_refresh(model: BaseModel) -> void:
	if _has_refresh_requested:
		return

	_has_refresh_requested = true
	call_deferred("_on_request_refresh", model)


func _on_request_refresh(model: BaseModel) -> void:
	_has_refresh_requested = false
	refresh(model)
