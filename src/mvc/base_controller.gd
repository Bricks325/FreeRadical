@abstract
extends Node
class_name BaseController
## 控制器基类。
##
## [BaseController] 是 MVC 架构中的控制器层，负责协调视图和模型之间的交互。


## 视图引用。
@export var view: BaseView

## 模型引用。
var model: BaseModel


func _ready() -> void:
    model = create_model()
    _connect_signals()
    refresh_view()


## 连接信号槽时调用的回调方法。
@abstract
func on_connect_signals() -> void


## 创建模型。
@abstract
func create_model() -> BaseModel


## 刷新视图。
func refresh_view() -> void:
    view.on_refresh(model)


## 请求刷新视图。
func request_refresh() -> void:
    view.request_refresh(model)


## 连接信号槽。
func _connect_signals() -> void:
    model.changed.connect(request_refresh)
    on_connect_signals()
