extends Control

@onready var slot_scene = preload("res://slot.tscn")
@onready var Slot = preload("res://slot.tscn")
@onready var board_grid = $ChessBoard/BoardGrid
@onready var piece_scene = preload("res://piece.tscn")
@onready var chess_board = $ChessBoard
@onready var bitboard = $BitBoard
@onready var generate_path = $GeneratePath

var grid_array := []
var piece_array := []

# Nombre de piece générée au total (utilisé pour l'id des pièced)
var piece_count: int = 0

# Liste des pièces encore en vie (une pièce morte est égal à null, la position dans la liste correspond à son ID)
var piece_list: Array = []

# Tableau 1D représentant la grille, int est l'id de la pièce sur la case (-1 -> pas de pièce)
var grid: Array[int] = []

# Listes des slots des cases (utilisé pour le positionnement graphique des pièces)
var slot_list: Array = []


var icon_offset := Vector2(40.5, 40.5)
var fen = "rnbqkbnr/pp1ppppp/8/2p5/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2"

var piece_selected = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	for i in range(64):
		create_slot(i)

#	var colorbit =0
#	for i in range(8):
#		for j in range(8):
#			if j%2 == colorbit:
#				grid_array[i*8+j].set_background(Color("696571"))
#		if colorbit == 0:
#			colorbit = 1
#		else: colorbit = 0
		
#	piece_array.resize(64)
#	piece_array.fill(0)

#	if GameData.should_parse_fen:
#		var timer = Timer.new()
#		add_child(timer)
#		timer.wait_time = 0.1  # court délai pour s'assurer que tout est chargé
#		timer.one_shot = true
#		timer.timeout.connect(func(): 
#			parse_fen(GameData.current_fen)
#			GameData.should_parse_fen = false
#			set_board_filter(bitboard.get_bitboard())
#			timer.queue_free()
#		)
#		timer.start()
	
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 0.1  # court délai pour s'assurer que tout est chargé
	timer.one_shot = true
	timer.timeout.connect(func():
		grid.resize(64)
		grid.fill(-1)
		parse_fen(GameData.current_fen)
		bitboard.init_bit_board(GameData.current_fen)
		timer.queue_free()
	)
	timer.start()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mouse_right") and piece_selected:
		piece_selected = null
		clear_board_filter()

func create_slot(id: int):
#	var new_slot = slot_scene.instantiate()
#	new_slot.slot_ID = grid_array.size()
#	board_grid.add_child(new_slot)
#	grid_array.push_back(new_slot)
#	new_slot.slot_clicked.connect(_on_slot_clicked)
	var new_slot = Slot.instantiate()
	new_slot.slot_ID = id
	
	# Initialise la couleur de la case
	var x = id % 8
	var y = id / 8
	if (x + y) % 2 == 1:
		new_slot.set_background(Color("696571"))
	
	board_grid.add_child(new_slot)
	slot_list.push_back(new_slot)
	new_slot.slot_clicked.connect(_on_slot_clicked)
	
	
func _on_slot_clicked(slot) -> void:
	
	print("Slot cliqued : " + str(slot.slot_ID))
	
	if piece_selected != null:
		
		
		if slot.state != DataHandler.slot_states.FREE:
			piece_selected = null
			clear_board_filter()
			return
		move_piece(piece_selected, slot.slot_ID)
		clear_board_filter()
		piece_selected = null
		
	else:
		
		clear_board_filter()
		piece_selected = null
		
		var piece_id = grid[slot.slot_ID]
		if piece_id == -1: return
		
		var piece_on_slot = piece_list[piece_id]
		if piece_on_slot == null: return
		
		print(piece_on_slot.type)
		_on_piece_selected(piece_on_slot)
		
		print(piece_on_slot.type)
	
	
#	if not piece_selected:
#		return
#	if slot.state != DataHandler.slot_states.FREE: return
#	move_piece(piece_selected, slot.slot_ID)
#	clear_board_filter()
#	piece_selected = null


func move_piece(piece, location) -> void:
#	if piece_array[location]:
#		remove_from_bitboard(piece_array[location])
#		piece_array[location].queue_free()
#		piece_array[location] = 0
		
	remove_from_bitboard(piece)	
	var tween = get_tree().create_tween()
	# tween.tween_property(piece, "global_position", grid_array[location].global_position + icon_offset, 0.2)
	tween.tween_property(piece, "global_position", slot_list[location].global_position + icon_offset, 0.2)
#	piece_array[piece.slot_ID] = 0 #delete place from original spot
#	piece_array[location] = piece #move it to the new location
#	piece.slot_ID = location
	bitboard.add_piece(63-location, piece.type)

	grid[piece.slot_ID] = -1
	grid[location] = piece.piece_id
	piece.slot_ID = location
	
func remove_from_bitboard(piece):
	bitboard.remove_piece(63-piece.slot_ID, piece.type)
	
func add_piece(piece_type, location) -> void:
	var new_piece = piece_scene.instantiate()
	chess_board.add_child(new_piece)
	new_piece.piece_id = piece_count
	new_piece.slot_ID = location
	new_piece.type = piece_type
	new_piece.load_icon(piece_type)
#	new_piece.global_position = grid_array[location].global_position + icon_offset
	new_piece.global_position = slot_list[location].global_position + icon_offset
	# piece_array[location] = new_piece
	# new_piece.slot_ID = location
	new_piece.piece_selected.connect(_on_piece_selected)
	piece_list.push_back(new_piece)
	grid[location] = new_piece.piece_id
	print("location : " + str(location) + " -> id :" + str(new_piece.piece_id))
	piece_count += 1
	
	
func _on_piece_selected(piece):
#	if piece_selected:
#		# _on_slot_clicked(grid_array[piece.slot_ID])
#		pass
#	else:
	piece_selected = piece
	var whiteBoard = bitboard.get_white_bitboard()
	var blackBoard = bitboard.get_black_bitboard()
	var isBlack := true
	var function_to_call : String
	var piece_type = piece.type % 6
	if piece.type<6: isBlack = false 
	match piece_type:
		0:
			function_to_call = "bishop_path"
		1:
			function_to_call = "king_path"
		2:
			function_to_call = "knight_path"
		3:
			function_to_call = "pawn_path"
		4:
			function_to_call = "queen_path"
		5:
			function_to_call = "rook_path"
	
	# Récupérer les bitboards appropriés selon la couleur
	var self_board = blackBoard if isBlack else whiteBoard
	var enemy_board = blackBoard if !isBlack else whiteBoard
	
	# Appeler la bonne fonction avec les paramètres appropriés
	var valid_moves = generate_path.call(function_to_call.to_lower(), 63 - piece.slot_ID, self_board, enemy_board, isBlack)
	set_board_filter(valid_moves)
	print("ICI")
		

# Met à jour les surbrillances des cases à partir d'un bitmap
func set_board_filter(bitmap: int):
	#print("Bitboard value: ", bitmap)
	for i in range(64):
		if bitmap & 1:
			#print("Bit ", i, " is set, highlighting slot ", 63-i)
			# grid_array[63-i].set_filter(DataHandler.slot_states.FREE)
			slot_list[63 - i].set_filter(DataHandler.slot_states.FREE)
		bitmap = bitmap >> 1

func clear_board_filter():
	for i in slot_list:
		i.set_filter()

func parse_fen(fen: String) -> void:
	var boardstate = fen.split(" ")
	var board_index := 0
	for i in boardstate[0]:
		if i == "/": continue
		if i.is_valid_int():
			board_index += i.to_int()
		else:
			add_piece(DataHandler.fen_dict[i], board_index)
			board_index += 1
			
func _on_test_button_pressed(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		clear_board_filter()
		# parse_fen(fen)
		# bitboard.init_bit_board(GameData.current_fen)
		# set_board_filter(bitboard.get_black_bitboard())
		# print(bitboard.get_bitboard())
		
		bitboard.debug_bitboard(bitboard.get_black_bitboard())
		bitboard.debug_bitboard(bitboard.get_white_bitboard())
		
		pass


# Reset du plateau
func _on_test_2_gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		clear_board_filter()
		piece_count = 0
		piece_list = []
		grid = []
		slot_list = []
		
		for child in board_grid.get_children():
			child.queue_free()
		
		for child in chess_board.get_children():
			if child is Piece:
				child.queue_free()
		
		_ready()
		
