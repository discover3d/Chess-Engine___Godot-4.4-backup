extends Node

const BOARD_SIZE = 8
const CELL_SIZE_PIXELS = 80
const MOVE_FAILED_ERROR_CODE = 1
const UNSELECTED_PIECE_INDEX = -1
const PIECES_TILEMAP_ATLAS_ID = 0

var starting_pos =  "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR"

var is_white_turn : bool = true
var selected_board_index : int = UNSELECTED_PIECE_INDEX
var winner = ""
var available_castlings = "KQkq"
var en_passant_index = -1
var fifty_moves_rule = 0
var max_board_repetitions = 0

var play_against_ai = true
var game_started = false

var prev_positions = []

var winner_reason = ""

var moves = {}
var bitboards = { "P": 0, "N": 0, "B": 0, "R": 0, "Q": 0, "K": 0,
				"p": 0, "n": 0, "b": 0, "r": 0, "q": 0, "k": 0 }
			
var piece_values = { "P": 100, "N": 320, "B": 320, "R": 500, "Q": 900, "K": 10000 }
var posicional_piece_values = {
	"P": [
		 0,  0,  0,  0,  0,  0,  0,  0,
		 5, 10, 10,-20,-20, 10, 10,  5,
		 5, -5,-10,  0,  0,-10, -5,  5,
		 0,  0,  0, 20, 20,  0,  0,  0,
		 5,  5, 10,25, 25, 10,  5,  5,
		10, 10, 20,30, 30, 20, 10, 10,
		50, 50, 50,50, 50, 50, 50, 50,
		 0,  0,  0,  0,  0,  0,  0,  0
	],
	"p": [
		 0,  0,  0,  0,  0,  0,  0,  0,
		50, 50, 50, 50, 50, 50, 50, 50,
		10, 10, 20, 30, 30, 20, 10, 10,
		 5,  5, 10, 25, 25, 10,  5,  5,
		 0,  0,  0, 20, 20,  0,  0,  0,
		 5, -5,-10,  0,  0,-10, -5,  5,
		 5, 10, 10,-20,-20, 10, 10,  5,
		 0,  0,  0,  0,  0,  0,  0,  0
	],
	"N": [
		-50,-40,-30,-30,-30,-30,-40,-50,
		-40,-20,  0,  0,  0,  0,-20,-40,
		-30,  0, 10, 15, 15, 10,  0,-30,
		-30,  5, 15, 20, 20, 15,  5,-30,
		-30,  0, 15, 20, 20, 15,  0,-30,
		-30,  5, 10, 15, 15, 10,  5,-30,
		-40,-20,  0,  5,  5,  0,-20,-40,
		-50,-40,-30,-30,-30,-30,-40,-50
	],
	"n": [
		-50,-40,-30,-30,-30,-30,-40,-50,
		-40,-20,  0,  5,  5,  0,-20,-40,
		-30,  5, 10, 15, 15, 10,  5,-30,
		-30,  0, 15, 20, 20, 15,  0,-30,
		-30,  5, 15, 20, 20, 15,  5,-30,
		-30,  0, 10, 15, 15, 10,  0,-30,
		-40,-20,  0,  0,  0,  0,-20,-40,
		-50,-40,-30,-30,-30,-30,-40,-50
	],
	"B": [
		-20,-10,-10,-10,-10,-10,-10,-20,
		-10,  0,  0,  0,  0,  0,  0,-10,
		-10,  0,  5, 10, 10,  5,  0,-10,
		-10,  5,  5, 10, 10,  5,  5,-10,
		-10,  0, 10, 10, 10, 10,  0,-10,
		-10, 10, 10, 10, 10, 10, 10,-10,
		-10,  5,  0,  0,  0,  0,  5,-10,
		-20,-10,-10,-10,-10,-10,-10,-20
	],
	"b": [
		-20,-10,-10,-10,-10,-10,-10,-20,
		-10,  5,  0,  0,  0,  0,  5,-10,
		-10, 10, 10, 10, 10, 10, 10,-10,
		-10,  0, 10, 10, 10, 10,  0,-10,
		-10,  5,  5, 10, 10,  5,  5,-10,
		-10,  0,  5, 10, 10,  5,  0,-10,
		-10,  0,  0,  0,  0,  0,  0,-10,
		-20,-10,-10,-10,-10,-10,-10,-20
	],
	"R": [
		 0,  0,  0,  5,  5,  0,  0,  0,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		 5, 10, 10, 10, 10, 10, 10,  5,
		 0,  0,  0,  0,  0,  0,  0,  0
	],
	"r": [
		 0,  0,  0,  0,  0,  0,  0,  0,
		 5, 10, 10, 10, 10, 10, 10,  5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		-5,  0,  0,  0,  0,  0,  0, -5,
		 0,  0,  0,  5,  5,  0,  0,  0
	],
	"Q": [
		-20,-10,-10, -5, -5,-10,-10,-20,
		-10,  0,  0,  0,  0,  0,  0,-10,
		-10,  0,  5,  5,  5,  5,  0,-10,
		 -5,  0,  5,  5,  5,  5,  0, -5,
		  0,  0,  5,  5,  5,  5,  0, -5,
		-10,  5,  5,  5,  5,  5,  0,-10,
		-10,  0,  5,  0,  0,  0,  0,-10,
		-20,-10,-10, -5, -5,-10,-10,-20
	],
	"q": [
		-20,-10,-10, -5, -5,-10,-10,-20,
		-10,  0,  5,  0,  0,  0,  0,-10,
		-10,  5,  5,  5,  5,  5,  0,-10,
		  0,  0,  5,  5,  5,  5,  0, -5,
		 -5,  0,  5,  5,  5,  5,  0, -5,
		-10,  0,  5,  5,  5,  5,  0,-10,
		-10,  0,  0,  0,  0,  0,  0,-10,
		-20,-10,-10, -5, -5,-10,-10,-20
	],
	"K": [
		 20, 30, 10,  0,  0, 10, 30, 20,
		 20, 20,  0,  0,  0,  0, 20, 20,
		-10,-20,-20,-20,-20,-20,-20,-10,
		-20,-30,-30,-40,-40,-30,-30,-20,
		-30,-40,-40,-50,-50,-40,-40,-30,
		-30,-40,-40,-50,-50,-40,-40,-30,
		-30,-40,-40,-50,-50,-40,-40,-30,
		-30,-40,-40,-50,-50,-40,-40,-30
	],
	"k": [
		-30,-40,-40,-50,-50,-40,-40,-30,
		-30,-40,-40,-50,-50,-40,-40,-30,
		-30,-40,-40,-50,-50,-40,-40,-30,
		-30,-40,-40,-50,-50,-40,-40,-30,
		-20,-30,-30,-40,-40,-30,-30,-20,
		-10,-20,-20,-20,-20,-20,-20,-10,
		 20, 20,  0,  0,  0,  0, 20, 20,
		 20, 30, 10,  0,  0, 10, 30, 20
	]
}



func set_starting_pos() -> void:
	load_from_fen(starting_pos)
	
func load_from_fen(fen : String) -> void:
	bitboards = { "P": 0, "N": 0, "B": 0, "R": 0, "Q": 0, "K": 0,
				"p": 0, "n": 0, "b": 0, "r": 0, "q": 0, "k": 0 }
	var i = 0
	var fen_splitted = fen.split("/")
	fen_splitted.reverse()
	for text in fen_splitted:
		for ch in text:
			if ch.is_valid_int():
				i += int(ch)
			else:
				bitboards[ch] |= (1 << i)
				i += 1
	
	var curr_pos = {"board": bitboards.duplicate(true), "moves": update_moves().duplicate(true)}
	prev_positions.append(curr_pos)

func update_castlings(moved_piece : int) -> void:
	var castling_piece_pairs = [["K", 7], ["Q", 0], ["k", 63], ["q", 56],
								["K", 4], ["Q", 4], ["k", 60], ["q", 60]]
	
	for pair in castling_piece_pairs:
		if moved_piece == pair[1]:
			var castling_index = available_castlings.find(pair[0])
			if castling_index != -1:
				available_castlings = available_castlings.erase(castling_index)
	
func make_castling(to : int) -> void:
	var player = "w" if is_white_turn else "b"
	match to:
		6: 
			update_castlings(get_king_index(player))
			move(7, 5, false)
		2: 
			update_castlings(get_king_index(player))
			move(0, 3, false)
		62: 
			update_castlings(get_king_index(player))
			move(63, 61, false)
		58: 
			update_castlings(get_king_index(player))
			move(56, 59, false)
			
func add_en_passant(to : int) -> void:
	if is_white_turn:
		en_passant_index = to - 8
	else:
		en_passant_index = to + 8
		
# Returns 0 if sucessful
func move(from : int, to : int, check_win = true, swicth_player = true) -> int:
	var piece = check_piece_at(from)
	
	if piece == "":
		return 1
		
	if !is_move_available(from, to):
		return 1
		
	var captured_index = -1
	
	if to == en_passant_index:
		if is_white_turn:
			captured_index = to - 8
		else:
			captured_index = to + 8
	else:
		captured_index = to
		
	var captured_piece = check_piece_at(captured_index) if captured_index != -1 else ""
	
	update_castlings(from)
	
	en_passant_index = -1
	
	# If king moved two squares
	if piece.to_upper() == "K" and abs(from % BOARD_SIZE - to % BOARD_SIZE) > 1:
		make_castling(to)
	
	# If pawn moved two squares
	if piece.to_upper() == "P" and abs(int(from / BOARD_SIZE) - int(to / BOARD_SIZE)) > 1:
		add_en_passant(to)

	if captured_piece != "" or piece.to_upper() == "P":
		fifty_moves_rule = 0
	
	if swicth_player:
		fifty_moves_rule += 1
		is_white_turn = !is_white_turn
		
	bitboards[piece] |= (1 << to)
	bitboards[piece] &= ~(1 << from)
	
	if captured_piece != "":
		bitboards[captured_piece] &= ~(1 << captured_index)
	
	if swicth_player:
		var curr_position = {"board": bitboards.duplicate(true), "moves": update_moves().duplicate(true)}
		prev_positions.append(curr_position)
	if check_win:
		winner = check_win()
	promote_pawn_to("Q")
	
	return 0
	
func check_win() -> String:
	if fifty_moves_rule == 50:
		winner_reason = "Draw by 50 moves rule"
		return "d"
	if check_board_repetition():
		winner_reason = "Draw by triple repetition"
		return "d"
	if !is_there_available_moves():
		if is_king_in_check("w"):
			winner_reason = "Black checkmated white"
			return "b"
		elif is_king_in_check("b"):
			winner_reason = "White checkmated black"
			return "w"
		else:
			winner_reason = "Draw by stealmate"
			return "d"
	
	return ""
			
func check_board_repetition() -> bool:
	var count = 0
	for pos in prev_positions:
		if bitboards == pos["board"] and moves == pos["moves"]:
			count += 1
	
	return count >= 3
	
	
func is_there_available_moves() -> bool:
	var prev_selected_board_index = selected_board_index
	for i in range(64):
		selected_board_index = i
		var selected_piece = check_piece_at(selected_board_index)
		
		if selected_piece == "":
			continue
		if is_white_turn and selected_piece == selected_piece.to_lower():
			continue
		if !is_white_turn and selected_piece == selected_piece.to_upper():
			continue
			
		update_moves()
		if moves[selected_board_index] != 0:
			selected_board_index = prev_selected_board_index
			return true
			
	selected_board_index = prev_selected_board_index
	return false
	
	
func is_king_in_check(king_color : String) -> bool:
	return is_cell_under_attack(king_color, get_king_index(king_color))
	
func check_piece_at(i : int) -> String:
	if i < 0:
		return ""
	var mask = 1 << i
	for k in bitboards.keys():
		if bitboards[k] & mask != 0:
			return k
	return ""
	
func is_move_available(from : int, to : int) -> bool:
	var mask = 1 << to
	
	if mask & moves[from] != 0:
		return true
		
	return false

func update_moves_based_on_checks() -> void:
	if selected_board_index == -1:
		return
	var piece = check_piece_at(selected_board_index)
	
	for i in range(64):
		if !(moves[selected_board_index] >> i & 1):
			continue
			
		var captured_piece = check_piece_at(i)
	
		bitboards[piece] |= (1 << i)
		bitboards[piece] &= ~(1 << selected_board_index)
		if captured_piece != "":
			bitboards[captured_piece] &= ~(1 << i)
		
		if is_white_turn and is_king_in_check("w"):
			moves[selected_board_index] &= ~(1 << i) 
		if !is_white_turn and is_king_in_check("b"):
			moves[selected_board_index] &= ~(1 << i) 
		
		bitboards[piece] |= (1 << selected_board_index)
		bitboards[piece] &= ~(1 << i)
		if captured_piece != "":
			bitboards[captured_piece] |= (1 << i)


func update_moves() -> Dictionary:
	for i in range(64):
		var piece = check_piece_at(i)

		match piece.to_upper():
			"P": moves[i] = get_pawn_moves(i)
			"N": moves[i] = get_knight_moves(i)
			"B": moves[i] = get_bishop_moves(i)
			"R": moves[i] = get_rook_moves(i)
			"Q": moves[i] = get_queen_moves(i)
			"K": moves[i] = get_king_moves(i)
			_:  moves[i] = 0
	
	update_moves_based_on_checks()
	return moves
		
func promote_pawn_to(new_piece : String) -> void:
	for i in range(56, 64):
		if (bitboards["P"] >> i) & 1:
			bitboards["P"] &= ~(1 << i)
			bitboards[new_piece.to_upper()] |= (1 << i)
			return
	for i in range(0, 8):
		if (bitboards["p"] >> i) & 1:
			bitboards["p"] &= ~(1 << i)
			bitboards[new_piece.to_lower()] |= (1 << i)
			return
	
func is_cell_under_attack(player : String, index : int) -> bool:
	var possible_pawn_offsets = [7, 9] if player == "w" else [-7, -9]
	var possible_knight_offsets = [17, 10, -6, -15, -17, -10, 6, 15]
	var possible_king_offsets = [7, 8, 9, 1, -1, -7, -8, -9]
	var directions = {"B": [7, 9, -7, -9], "R": [1, 8, -1, -8]}
		
	for i in possible_knight_offsets:
		var attacking_piece = "n" if player == "w" else "N"
		var curr = index + i
		if (curr >= BOARD_SIZE * BOARD_SIZE or curr < 0 or
			abs(curr % BOARD_SIZE - index % BOARD_SIZE) > 2):
				continue
		if check_piece_at(curr) == attacking_piece:
			return true
	
	for i in possible_king_offsets:
		var attacking_piece = "k" if player == "w" else "K"
		var curr = index + i
		if (curr >= BOARD_SIZE * BOARD_SIZE or curr < 0 or
			abs(curr % BOARD_SIZE - index % BOARD_SIZE) > 1):
				continue
		if check_piece_at(curr) == attacking_piece:
			return true
				
	for i in possible_pawn_offsets:
		var attacking_piece = "p" if player == "w" else "P"
		var curr = index + i
		if (curr >= BOARD_SIZE * BOARD_SIZE or curr < 0 or
			abs(curr % BOARD_SIZE - index % BOARD_SIZE) > 1):
				continue
		if check_piece_at(curr) == attacking_piece:
			return true
			
	for piece_dirs in directions:
		var attacking_piece = piece_dirs.to_lower() if player == "w" else piece_dirs
		var attacking_queen = "q" if player == "w" else "Q"
		for dir in directions[piece_dirs]:
			var curr = index
			while true:
				var prev_x = curr % BOARD_SIZE
				curr += dir
				var new_x = curr % BOARD_SIZE
			
				var piece = check_piece_at(curr)
			
				if curr >= BOARD_SIZE * BOARD_SIZE or curr < 0:
					break
				if abs(new_x - prev_x) > 1:
					break
				
				if piece == attacking_piece or piece == attacking_queen:
					return true
				elif piece != "":
					break
	return false
	
func get_pawn_moves(from : int) -> int:
	var piece = check_piece_at(from)
	var is_white = piece == piece.to_upper()

	var bitmap = 0
	var starting_row = 1 if is_white else 6
	var positions = {   "front": from + 8 if is_white else from - 8,
						"two_front": from + 16 if is_white else from - 16,
						"left": from + 7 if is_white else from - 7,
						"right": from + 9 if is_white else from - 9}

	var pieces = {	"front": check_piece_at(positions["front"]),
					"two_front": check_piece_at(positions["two_front"]),
					"left": check_piece_at(positions["left"]),
					"right": check_piece_at(positions["right"])}

				
	if pieces["front"] == "":
		bitmap |= (1 << (positions["front"]))
		
		if int(from / BOARD_SIZE) == starting_row:
			if pieces["two_front"] == "":
				bitmap |= (1 << (positions["two_front"]))
			
	if is_white:
		if (from % BOARD_SIZE > 0 and
			pieces["left"] != "" and
			pieces["left"].to_lower() == pieces["left"] or
			positions["left"] == en_passant_index):
				
				bitmap |= (1 << (positions["left"]))
				
		if (from % BOARD_SIZE < 7 and
			pieces["right"] != "" and
			pieces["right"].to_lower() == pieces["right"] or
			positions["right"] == en_passant_index):
			
				bitmap |= (1 << (positions["right"]))
	else:
		if (from % BOARD_SIZE < 7 and
			pieces["left"] != "" and
			pieces["left"].to_upper() == pieces["left"] or
			positions["left"] == en_passant_index):
			
				bitmap |= (1 << (positions["left"]))
			
		if (from % BOARD_SIZE > 0 and
			pieces["right"] != "" and
			pieces["right"].to_upper() == pieces["right"] or
			positions["right"] == en_passant_index):
			
				bitmap |= (1 << (positions["right"]))
			
	return bitmap
	
func get_knight_moves(from : int) -> int:
	var piece = check_piece_at(from)
	var is_white = piece == piece.to_upper()

	var bitmap = 0
	var positions = [17, 10, -6, -15, -17, -10, 6, 15]
	
	for pos in positions:
		# Out-of-bounds checks
		if from + pos > 63 or from + pos < 0:
			continue
		if abs(((from + pos) % BOARD_SIZE) - (from % BOARD_SIZE)) > 2:
			continue
			
		var to_piece = check_piece_at(from + pos)
		if piece == "":
			bitmap |= (1 << from + pos)
		elif is_white and to_piece.to_lower() == to_piece:
			bitmap |= (1 << from + pos)
		elif !is_white and to_piece.to_upper() == to_piece:
			bitmap |= (1 << from + pos)
	
	return bitmap
	
func get_rook_moves(from : int) -> int:
	var bitmap = get_moves_custom_directions(from, [8, 1, -8, -1])
	return bitmap

func get_bishop_moves(from : int) -> int:
	var bitmap = get_moves_custom_directions(from, [7, 9, -7, -9])
	return bitmap
	
func get_queen_moves(from : int) -> int:
	var bitmap = get_moves_custom_directions(from, [7, 9, -7, -9, 8, 1, -8, -1])
	return bitmap

func get_king_moves(from : int) -> int:
	var piece = check_piece_at(from)
	var is_white = piece == piece.to_upper()

	var bitmap = 0
	var positions = [7, 8, 9, 1, -7, -8, -9, -1]

	for pos in positions:
		# Out-of-bounds checks
		if from + pos > 63 or from + pos < 0:
			continue
		if abs(((from + pos) % BOARD_SIZE) - (from % BOARD_SIZE)) > 1:
			continue
		if is_cell_under_attack("w" if is_white else "b", from + pos):
			continue
			
		var to_piece = check_piece_at(from + pos)
		if to_piece == "":
			bitmap |= (1 << from + pos)
		elif is_white and to_piece.to_lower() == to_piece:
			bitmap |= (1 << from + pos)
		elif !is_white and to_piece.to_upper() == to_piece:
			bitmap |= (1 << from + pos)
	
	if is_white:
		if is_castling_available("K"):
			bitmap |= (1 << from + 2)
		if is_castling_available("Q"):
			bitmap |= (1 << from - 2)
	else:
		if is_castling_available("k"):
			bitmap |= (1 << from + 2)
		if is_castling_available("q"):
			bitmap |= (1 << from - 2)
	
	return bitmap

func get_moves_custom_directions(from : int, directions : Array) -> int:
	var piece = check_piece_at(from)
	var is_white = piece == piece.to_upper()
	
	var bitmap = 0
	for dir in directions:
		var curr = from
		while true:
			var prev_x = curr % BOARD_SIZE
			curr += dir
			var new_x = curr % BOARD_SIZE
			
			var to_piece = check_piece_at(curr)
			
			if curr >= BOARD_SIZE * BOARD_SIZE or curr < 0:
				break
			if abs(new_x - prev_x) > 1:
				break
				
			if to_piece != "":
				if to_piece.to_upper() == to_piece:
					if !is_white:
						bitmap |= (1 << (curr))
					break
				elif to_piece.to_lower() == to_piece:
					if is_white:
						bitmap |= (1 << (curr))
					break
					
			bitmap |= (1 << (curr))
			
	return bitmap
	
func vector2_to_board_index(v : Vector2i) -> int:
	return int(BOARD_SIZE * abs(v.y - (BOARD_SIZE - 1)) + v.x)
	
func get_bitmap(piece : String) -> int:
	return bitboards[piece]

func get_selected_board_index() -> int:
	return selected_board_index

func set_selected_board_index(i : int) -> void:
	selected_board_index = i

func get_king_index(player : String) -> int:
	var bitmap = bitboards["K" if player == "w" else "k"]
	for i in range(64):
		if bitmap & 1:
			return i
		bitmap = bitmap >> 1
	return 0

func is_castling_available(castling : String) -> bool:
	match castling:
		"q":
			var king_pos = get_king_index("b")
			if (check_piece_at(king_pos - 1) == "" 
			and check_piece_at(king_pos - 2) == "" 
			and check_piece_at(king_pos - 3) == ""
			and !is_cell_under_attack("b", king_pos - 1)
			and !is_cell_under_attack("b", king_pos - 2)
			and !is_cell_under_attack("b", king_pos - 3)):
				if "q" in available_castlings:
					return true
		"k":
			var king_pos = get_king_index("b")
			if (check_piece_at(king_pos + 1) == "" 
			and check_piece_at(king_pos + 2) == ""
			and !is_cell_under_attack("b", king_pos - 1)
			and !is_cell_under_attack("b", king_pos - 2)):
				if "k" in available_castlings:
					return true
		"Q":
			var king_pos = get_king_index("w")
			if (check_piece_at(king_pos - 1) == ""
			and check_piece_at(king_pos - 2) == ""
			and check_piece_at(king_pos - 3) == ""
			and !is_cell_under_attack("w", king_pos - 1)
			and !is_cell_under_attack("w", king_pos - 2)
			and !is_cell_under_attack("w", king_pos - 3)):
				if "Q" in available_castlings:
					return true
		"K":
			var king_pos = get_king_index("w")
			if (check_piece_at(king_pos + 1) == ""
			and check_piece_at(king_pos + 2) == ""
			and !is_cell_under_attack("w", king_pos + 1)
			and !is_cell_under_attack("w", king_pos + 2)):
				if "K" in available_castlings:
					return true
	return false

func get_curr_moves() -> int:
	return moves[selected_board_index]

func is_terminal() -> bool:
	return winner != ""

func get_piece_value(piece : String) -> int:
	return piece_values[piece.to_upper()]

func get_positional_piece_value(piece : String, pos : int) -> int:
	return posicional_piece_values[piece][pos]
