extends Node2D

@onready var clone_manager: CloneManager = $CloneManager
@onready var hud = $UI/HUD
@onready var postprocessing = $Postprocessing
@onready var rec_indicator: RecIndicator = $RecIndicator

func _ready() -> void:
	clone_manager.slots_changed.connect(hud.render)
	clone_manager.recording_changed.connect(postprocessing.set_recording)
	clone_manager.recording_changed.connect(rec_indicator.set_recording)
	
	hud.clone_delete_requested.connect(
		clone_manager.remove_clone
	)
	
	hud.render(clone_manager.get_slot_states())
