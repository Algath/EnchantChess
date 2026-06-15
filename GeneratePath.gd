extends Node

func _ready():
	pass

func _process(delta):
	pass

func print_bitboard(board):
	for y in range(7, -1, -1):
		var line = ""
		for x in range(8):
			var pos = y * 8 + x
			line += "1 " if (board & (1 << pos)) != 0 else "0 "
		print(line)
	print("")


# Retourne les déplacements de la tour -> elle ne se déplace que de 1 case
func rook_path(rook_position, self_board, occupied_board, is_black):
	var legal_moves = 0
	var direction = [1, -1, 8, -8]
	# Calculate moves to the right
	for dir in direction:
		var targetPos = rook_position + dir
		
		if (dir == 1 and rook_position % 8 == 7):
			continue
		elif (dir == -1 and rook_position % 8 == 0):
			continue
		if (targetPos < 0 or targetPos >= 64):
			continue
			
		if (occupied_board & (1 << targetPos)) != 0:
			continue
			
		if (self_board & (1 << targetPos)) != 0:
			continue
			
		legal_moves |= 1 << targetPos
	return legal_moves


# Retourne les déplacements du cheval -> identique au classique
func knight_path(position, self_board, enemy_board, is_black):
	var legal_moves = 0
	var moves = [17, 10, -6, -15, -17, -10, 6, 15]  # dans le sens anti-horaire

	var col = position % 8
	var row = position / 8

	for move in moves:

		if col > 6 && (move == 17 || move == -15):
			continue

		if col > 5 && (move == 10 || move == -6):
			continue

		if col < 2 && (move == -10 || move == 6):
			continue

		if col < 1 && (move == -17 || move == 15):
			continue

		var p = position + move
		
		if p < 0 || p >= 64:
			continue
			
		if (enemy_board & (1 << p)) != 0:
			continue
			
		if (self_board & (1 << p)) != 0:
			continue
		
		legal_moves |= 1 << p

	return legal_moves


# Retourne les déplacements de la sorcière -> en diagonal et en traversant les bords du plateau
func bishop_path(bishop_position, self_board, enemy_board, is_black):
	var legal_moves = 0
	var dirs = [[1,1], [1,-1], [-1,1], [-1,-1]]
	
	var row = bishop_position / 8
	var col = bishop_position % 8
	
	for dir in dirs:
		var r = row
		var c = col
		
		while true:
			
			r = (r + dir[0] + 8) % 8
			c = (c + dir[1] + 8) % 8
			
			var i = r * 8 + c
			
			if i == bishop_position:
				break
				
			if (enemy_board & (1 << i)) != 0:
				break
			if (self_board & (1 << i)) != 0:
				break
				
			legal_moves |= 1 << i
			
	return legal_moves
	

# Retourne les déplacements de la reine du givre -> diagonale + horizontale + verticale classique
func queen_path(queen_position, self_board, enemy_board, is_black):
	var legal_moves = 0
	
	var disp = [-9, 7, -7, 9, # diagonales
				-8, 1, -1, 8] # horizontale + verticale
	
	for d in disp:
		
		for i in range(8):
			
			var p = queen_position + i * d
			
			if p < 0 || p > 64:
				break
				
			if p == queen_position:
				continue
			
			if (enemy_board & (1 << p)) != 0:
				break

			if (self_board & (1 << p)) != 0:
				break
			
			# Pas téléportation horizontale
			if d == 1 || d == -1:
				if p / 8 != queen_position / 8:
					break
				
			# Pas téléportation en diagonale
			if abs((p % 8) - (queen_position % 8)) > i:
				break
				
			legal_moves |= 1 << p
	
	return legal_moves


# Retourne les déplacements du roi -> il n'en a pas
func king_path(king_position, self_board, enemy_board, is_black):
	return 0


# Retorune les actions possible du roi -> ce déplacer sur une une pièce amie pour s'enfuir
func king_attack(king_position, self_board, enemy_board, is_black):
	var king_mask = 0
	
	# Génération du masque standard du roi (toutes les cases adjacentes)
	var standard_king_mask = 460039
	var shift_amount = king_position - 9
	
	if shift_amount >= 0:
		standard_king_mask <<= shift_amount
	else:
		standard_king_mask >>= -shift_amount
	
	# Ajustements pour les bords de l'échiquier
	if king_position % 8 > 6:
		standard_king_mask &= ~0x303030303030303
	
	if king_position % 8 < 1:
		standard_king_mask &= ~0x4040404040404040
	
	# Le roi ne peut se déplacer QUE sur les cases occupées par ses propres pièces
	king_mask = standard_king_mask & self_board
	
	# On retire la position du roi lui-même (il ne peut pas rester sur place)
	king_mask &= ~(1 << king_position)
	
	return king_mask


# Retourne les déplacements possible du pion
func pawn_path(pawn_position, self_board, enemy_board, is_black):
	var pawn_mask = 0
	
	if is_black:
		# Pour les pions noirs, le déplacement est toujours d'une case vers le bas
		pawn_mask = 0x80000000000000  # Un seul bit pour avancer d'une case
		pawn_mask >>= 63 - pawn_position
	else:
		# Pour les pions blancs, le déplacement est toujours d'une case vers le haut
		pawn_mask = 0x100  # Un seul bit pour avancer d'une case
		pawn_mask <<= pawn_position
	
	# Vérifier si la case devant est occupée (par une pièce amie ou ennemie)
	# Si oui, annuler le mouvement
	pawn_mask &= ~(self_board | enemy_board)
	
	# On ne garde pas la partie attack_mask car les pions ne peuvent plus attaquer
	
	return pawn_mask
