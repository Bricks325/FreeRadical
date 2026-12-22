@abstract
extends RefCounted
class_name BaseModel
## 模型基类。
##
## [BaseModel] 是 MVC 架构中的模型层，负责存储和管理数据。


## 模型变化信号。
signal changed


## 发送模型变化信号。
func emit_changed() -> void:
	changed.emit()
