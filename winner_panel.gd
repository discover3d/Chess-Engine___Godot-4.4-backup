extends Panel

@onready var winner_label = %winner_label
@onready var reason_label = %reason_label

func display_winner(winner : String, reason : String) -> void:
	match winner:
		"w": winner_label.text = "White wins!"
		"b": winner_label.text = "Black wins!"
		"d": winner_label.text = "It's a draw!"
	
	reason_label.text = reason
