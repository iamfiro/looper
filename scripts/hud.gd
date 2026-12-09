extends Control

const ICON_SCENE = preload("res://scene/clone_status_icon.tscn")

@onready var container: HBoxContainer = $VBoxContainer/HBoxContainer

var icons: Array[CloneStatusIcon] = []

func render(states: Array[bool]) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
		
	icons.clear()
	
	for active in states:
		var icon := ICON_SCENE.instantiate() as CloneStatusIcon
		
		container.add_child(icon)
		icon.set_active(active)
		
		icons.append(icon)

func set_icon_active(index: int, active: bool) -> void:
	if index >= 0 and index < icons.size():
		icons[index].set_active(active)

func _ready() -> void:
	render([true, false, false, false])
