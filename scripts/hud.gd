extends Control

const ICON_SCENE = preload("res://scene/clone_status_icon.tscn")

@onready var container: HBoxContainer = $VBoxContainer/HBoxContainer

signal clone_delete_requested(index: int)

var icons: Array[CloneStatusIcon] = []

func render(states: Array[bool]) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
		
	icons.clear()
	
	for i in (states.size()):
		var icon := ICON_SCENE.instantiate() as CloneStatusIcon
		
		container.add_child(icon)
		icon.set_active(states[i])
		
		icon.delete_requested.connect(
			_on_icon_delete_requested.bind(i)
		)
		
		icons.append(icon)

func _on_icon_delete_requested(index: int) -> void:
	clone_delete_requested.emit(index)
	
func set_icon_active(index: int, active: bool) -> void:
	if index >= 0 and index < icons.size():
		icons[index].set_active(active)

func _ready() -> void:
	render([true, false, false, false])
