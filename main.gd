extends Control

# Called before the node enter in the scene : js
func _enter_tree():
	print("EnchantChess 2.0 - Copyright (c) 2025-2026")
	DataHandler.setup_assets_path()


# Called when the node enters the scene tree for the first time.
func _ready():
	$Gui.visible = false
	$LanMenu.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
