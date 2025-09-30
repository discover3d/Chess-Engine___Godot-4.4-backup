extends Control

@onready var player1_timer_label = %player1_timer_label
@onready var player2_timer_label = %player2_timer_label

func update_player_timer(seconds : int) -> void:
	var minutes = int(seconds / 60.)
	seconds %= 60
	var seconds_text = str(seconds)
	
	if seconds < 10:
		seconds_text = "0" + str(seconds)
	
	if Board.is_white_turn:
		player1_timer_label.text = str(minutes) + ":" + seconds_text
	else:
		player2_timer_label.text = str(minutes) + ":" + seconds_text


func _on_play_button_pressed() -> void:
	Board.game_started = true
	
