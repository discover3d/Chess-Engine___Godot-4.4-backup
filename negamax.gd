extends Node

const MAX_DEPTH = 2


func make_move() -> void:
    var best_move = {"from": -1, "to": -1}
    var best_score = -1000000

    var moves = get_moves_in_an_array()
    

    for move in moves:
        print(best_score)
        var piece = Board.check_piece_at(move["from"])
        if piece == piece.to_upper():
            continue

        var captured_piece = Board.check_piece_at(move["to"])
	
        Board.bitboards[piece] |= (1 << move["from"])
        Board.bitboards[piece] &= ~(1 << move["to"])
        if captured_piece != "":
            Board.bitboards[captured_piece] &= ~(1 << move["from"])

        var score = -negamax(0, -1000000, 1000000)

        # Undo move
        Board.bitboards[piece] |= (1 << move["from"])
        Board.bitboards[piece] &= ~(1 << move["to"])
        if captured_piece != "":
            Board.bitboards[captured_piece] |= (1 << move["to"])

        if score > best_score:
            best_score = score
            best_move = move
        

    Board.selected_board_index = best_move["from"]
    Board.move(best_move["from"], best_move["to"])


func negamax(depth : int, alpha : int, beta : int) -> int:
    if depth >= MAX_DEPTH or Board.is_terminal():
        return evaluate()
    
    var best_score = -float("inf")
    for move in get_moves_in_an_array():

        var captured_piece = Board.check_piece_at(move["to"])
        var piece = Board.check_piece_at(move["from"])
	
        Board.bitboards[piece] |= (1 << move["from"])
        Board.bitboards[piece] &= ~(1 << move["to"])
        if captured_piece != "":
            Board.bitboards[captured_piece] &= ~(1 << move["from"])

        var score = -negamax(depth + 1, -beta, -alpha)

        # Undo move
        Board.bitboards[piece] |= (1 << move["from"])
        Board.bitboards[piece] &= ~(1 << move["to"])
        if captured_piece != "":
            Board.bitboards[captured_piece] |= (1 << move["to"])

        best_score = max(best_score, score)
        alpha = max(alpha, score)

        if alpha >= beta:
            break
    
    return best_score


func evaluate() -> int:
    var winner = Board.check_win()
    if winner == "w":
        return 1000
    elif winner == "b":
        return -1000
    elif winner == "d":
        return 0

    return count_material()


func count_material() -> int:
    var total_score = 0

    for piece in Board.bitboards:
        var piece_score = 0
        for i in range(64):
            if (Board.bitboards[piece] >> i & 1):

                piece_score += Board.get_piece_value(piece) + Board.get_positional_piece_value(piece, i)
        
        if piece == piece.to_upper():
            total_score += piece_score
        else:
            total_score -= piece_score
    
    return total_score


func count_amount_of_pieces(piece : String) -> int:
    var count = 0
    for i in range(64):
        if (Board.bitboards[piece] >> i & 1):
            count += 1
    return count

func get_moves_in_an_array() -> Array:
    var moves = []
    for i in Board.moves:
        for j in range(64):
            if (Board.moves[i] >> j & 1):
                moves.append({"from": i, "to": j})
    return moves
