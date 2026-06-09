extends Node2D
class_name Piece

@onready var icon_path = $Icon

signal piece_selected(piece)

# Type de la pièce
var type: int

# identitfiant de la pièce
var piece_id: int

# ID du slot ou la pièce est placé (position dans la grille 1D)
var slot_ID := -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_icon(piece_name) -> void:
	icon_path.texture = load(DataHandler.assets[piece_name])

#func _on_icon_gui_input(event: InputEvent) -> void:
#	if event.is_action_pressed("mouse_left"):
#		# emit_signal("piece_selected", self)
		
