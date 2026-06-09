extends ColorRect

@onready var filter_path = $Filter

signal slot_clicked(slot)

var slot_ID := -1
var state = DataHandler.slot_states.NONE

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_background(c) -> void:
	color = c

func set_filter(color = DataHandler.slot_states.NONE):
	state = color
	match color:
		DataHandler.slot_states.NONE:
			filter_path.color = Color(0,0,0,0)			# Transparent
		DataHandler.slot_states.FREE:
			# filter_path.color = Color(0.3,0,0,0.3)	# Red
			filter_path.color = Color(0,0,0.3,0.3)		# Blue
		DataHandler.slot_states.ATTACK:
			#filter_path.color = Color(0,0,0.6,0.9)		# Je sais pas
			filter_path.color = Color(0.3,0,0,0.3)		# Red
	pass

func _on_filter_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("mouse_left"):
		emit_signal("slot_clicked", self)
