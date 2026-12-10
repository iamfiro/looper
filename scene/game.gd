extends Node2D

@onready var clone_manager: CloneManager = $CloneManager
@onready var hud = $UI/HUD

func _ready() -> void:
	clone_manager.slots_changed.connect(hud.render)
	
	hud.clone_delete_requested.connect(
		clone_manager.remove_clone
	)
	
	hud.render(clone_manager.get_slot_states())
