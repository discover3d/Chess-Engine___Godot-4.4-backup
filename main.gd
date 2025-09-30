extends Node2D

const PIECES_SCALE = Vector2(4.0, 4.0)

@onready var pieces_tilemap = $pieces
@onready var moves_tilemap = $moves
@onready var selections_tilemap = $selections
@onready var winner_panel = $winner_panel
@onready var ui = $ui

var player1_time = 120
var player2_time = 600
var transcurred_seconds = 0
var is_terminal = false
		
var tilemap_atlas_coords = {"P": Vector2(0, 0), 
					"N": Vector2(2, 0),
					"B": Vector2(3, 0),
					"R": Vector2(1, 0),
					"Q": Vector2(4, 0),
					"K": Vector2(5, 0),
					"p": Vector2(0, 1), 
					"n": Vector2(2, 1),
					"b": Vector2(3, 1),
					"r": Vector2(1, 1),
					"q": Vector2(4, 1),
					"k": Vector2(5, 1),
					"move": Vector2(6, 0),
					"selected": Vector2(6, 1)}


func _ready() -> void:
	Board.set_starting_pos()
	
	draw_board()


func _process(delta: float) -> void:
	transcurred_seconds += delta

	if !Board.game_started:
		Board.set_starting_pos()
	
		draw_board()
		return
	
	if is_terminal:
		return

	update_players_timers()

	check_and_display_winner()
	
	

func update_players_timers() -> void:
	if transcurred_seconds > 1:
		transcurred_seconds = 0
		if Board.is_white_turn:
			player1_time -= 1
			ui.update_player_timer(player1_time)
		else:
			player2_time -= 1
			ui.update_player_timer(player2_time)


func check_and_display_winner() -> void:
	if player1_time <= 0:
		display_player1_out_of_time()
		
	elif player2_time <= 0:
		display_player2_out_of_time()
		
	elif Board.is_terminal():
		display_if_board_is_terminal()


func display_player1_out_of_time() -> void:
	is_terminal = true
	winner_panel.visible = true
	var reason = "White ran out of time"
	winner_panel.display_winner("b", reason)


func display_player2_out_of_time() -> void:
	is_terminal = true
	winner_panel.visible = true
	var reason = "Black ran out of time"
	winner_panel.display_winner("w", reason)


func display_if_board_is_terminal() -> void:
	is_terminal = true
	winner_panel.visible = true
	winner_panel.display_winner(Board.winner, Board.winner_reason)


func _unhandled_input(event: InputEvent) -> void:
	if is_terminal or !Board.game_started:
		return
	if (event is InputEventMouseButton
	and event.pressed
	and event.button_index == MOUSE_BUTTON_LEFT):

		var board_coords = Vector2i(event.position / Board.CELL_SIZE_PIXELS)

		if pieces_tilemap.get_cell_atlas_coords(board_coords) != null:
			var board_index = Board.vector2_to_board_index(board_coords)
			var piece_clicked = Board.check_piece_at(board_index)
			var selected_board_index = Board.get_selected_board_index()	
					
			if board_index == selected_board_index:
				unselect()
				
			elif piece_clicked == "" or is_capture(piece_clicked):
				make_move(selected_board_index, board_index)
				unselect()
				if Board.play_against_ai:
					Negamax.make_move()
					draw_board()

			else:
				select_piece(board_coords)


func is_capture(piece_clicked : String) -> bool:
	if Board.is_white_turn:
		return (piece_clicked == piece_clicked.to_lower())
	else:
		return (piece_clicked == piece_clicked.to_upper())


func unselect() -> void:
	Board.set_selected_board_index(Board.UNSELECTED_PIECE_INDEX)
	moves_tilemap.clear()
	selections_tilemap.clear()


func make_move(from : int, to : int) -> void:
	if from != Board.UNSELECTED_PIECE_INDEX:
		if Board.move(from, to) == Board.MOVE_FAILED_ERROR_CODE:
			return
		draw_board()


func select_piece(piece_coords : Vector2i) -> void:
	var piece_index = Board.vector2_to_board_index(piece_coords)
	Board.set_selected_board_index(piece_index)
	selections_tilemap.clear()
	selections_tilemap.set_cell(piece_coords, Board.PIECES_TILEMAP_ATLAS_ID, tilemap_atlas_coords["selected"])
	Board.update_moves()
	draw_moves()


func draw_moves() -> void:
	moves_tilemap.clear()
	
	for i in range(64):
		if (Board.get_curr_moves() >> i) & 1:
			var board_coords = convert_bit_pos_in_int_to_board_coords(i)
			moves_tilemap.set_cell(board_coords, 0, tilemap_atlas_coords["move"])
			

func convert_bit_pos_in_int_to_board_coords(i : int) -> Vector2i:
	var cell_index = Board.vector2_to_board_index(Vector2i(i % Board.BOARD_SIZE, floor(i / Board.BOARD_SIZE)))
	var x = cell_index % Board.BOARD_SIZE
	var y = floor(cell_index / Board.BOARD_SIZE)
	return Vector2i(x, y)


func draw_board() -> void:
	pieces_tilemap.clear()
	
	var pieces = tilemap_atlas_coords.keys()
	for piece in pieces:
		if piece != "selected" and piece != "move":
			draw_piece(piece)
		

func draw_piece(piece : String) -> void:
	var bitmap = Board.get_bitmap(piece)
	for i in range(64):
		if (bitmap >> i) & 1:
			var board_coords = convert_bit_pos_in_int_to_board_coords(i)
			pieces_tilemap.set_cell(board_coords, 0, tilemap_atlas_coords[piece])
