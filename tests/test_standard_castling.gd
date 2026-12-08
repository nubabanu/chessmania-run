extends SceneTree

func _initialize() -> void:
	var chess_script = load("res://Standard/Standard_Scenes/standard_chess.gd")
	var chess = chess_script.new()
	var failures: Array = []
	_test_start_position_cannot_castle(chess, failures)
	_test_clear_back_rank_can_castle_both_ways(chess, failures)
	_test_no_castle_while_in_check(chess, failures)
	_test_blocked_kingside_square(chess, failures)
	_test_rook_travels_with_the_king(chess, failures)
	if failures.size() > 0:
		for failure in failures:
			push_error(failure)
		quit(1)
	else:
		print("standard castling tests passed")
		quit(0)


func _empty_board() -> Array:
	var board = []
	for _row in 8:
		var row = []
		for _col in 8:
			row.append(0)
		board.append(row)
	return board


func _reset_rights(chess) -> void:
	chess.white_king = false
	chess.black_king = false
	chess.white_rook_left = false
	chess.white_rook_right = false
	chess.black_rook_left = false
	chess.black_rook_right = false


func _has_square(moves: Array, square: Vector2) -> bool:
	for move in moves:
		if move.x == square.x and move.y == square.y:
			return true
	return false


func _test_start_position_cannot_castle(chess, failures: Array) -> void:
	chess.board = [
		[4, 2, 3, 5, 6, 3, 2, 4],
		[1, 1, 1, 1, 1, 1, 1, 1],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[-1, -1, -1, -1, -1, -1, -1, -1],
		[-4, -2, -3, -5, -6, -3, -2, -4],
	]
	_reset_rights(chess)
	var moves = chess.get_king_moves(Vector2(0, 4), true)
	if _has_square(moves, Vector2(0, 6)) or _has_square(moves, Vector2(0, 2)):
		failures.append("castling was offered while pieces still stand between the king and the rooks")


func _test_clear_back_rank_can_castle_both_ways(chess, failures: Array) -> void:
	chess.board = _empty_board()
	chess.board[0][0] = 4
	chess.board[0][4] = 6
	chess.board[0][7] = 4
	chess.board[7][4] = -6
	_reset_rights(chess)
	var moves = chess.get_king_moves(Vector2(0, 4), true)
	if not _has_square(moves, Vector2(0, 6)):
		failures.append("kingside castling was not offered on a clear back rank")
	if not _has_square(moves, Vector2(0, 2)):
		failures.append("queenside castling was not offered on a clear back rank")


func _test_no_castle_while_in_check(chess, failures: Array) -> void:
	chess.board = _empty_board()
	chess.board[0][0] = 4
	chess.board[0][4] = 6
	chess.board[0][7] = 4
	chess.board[7][4] = -4
	_reset_rights(chess)
	var moves = chess.get_king_moves(Vector2(0, 4), true)
	if _has_square(moves, Vector2(0, 6)) or _has_square(moves, Vector2(0, 2)):
		failures.append("castling was offered while the king is in check from the e-file rook")


func _test_blocked_kingside_square(chess, failures: Array) -> void:
	chess.board = _empty_board()
	chess.board[0][0] = 4
	chess.board[0][4] = 6
	chess.board[0][5] = 2
	chess.board[0][7] = 4
	chess.board[7][4] = -6
	_reset_rights(chess)
	var moves = chess.get_king_moves(Vector2(0, 4), true)
	if _has_square(moves, Vector2(0, 6)):
		failures.append("kingside castling was offered with a knight on f1")
	if not _has_square(moves, Vector2(0, 2)):
		failures.append("queenside castling was blocked by a piece that only occupies f1")


func _test_rook_travels_with_the_king(chess, failures: Array) -> void:
	chess.board = _empty_board()
	chess.board[0][0] = 4
	chess.board[0][4] = 6
	chess.board[0][7] = 4
	_reset_rights(chess)
	var origin = Vector2(0, 4)
	var dest = Vector2(0, 6)
	chess.board[dest.x][dest.y] = chess.board[origin.x][origin.y]
	chess.board[origin.x][origin.y] = 0
	chess.shift_castling_rook(chess.board, origin, dest)
	if chess.board[0][6] != 6 or chess.board[0][5] != 4 or chess.board[0][7] != 0 or chess.board[0][4] != 0:
		failures.append("kingside castling did not leave the king on g1 and the rook on f1")
	chess.undo_castling_rook(chess.board, origin, dest)
	chess.board[origin.x][origin.y] = chess.board[dest.x][dest.y]
	chess.board[dest.x][dest.y] = 0
	if chess.board[0][4] != 6 or chess.board[0][7] != 4 or chess.board[0][5] != 0 or chess.board[0][6] != 0:
		failures.append("undoing kingside castling did not restore the king and the rook")
