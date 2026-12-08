extends SceneTree

func _initialize() -> void:
	var chess_script = load("res://Tamerlane/Scenes/tamerlane_chess.gd")
	var chess = chess_script.new()
	var failures: Array = []
	_test_king_cannot_step_onto_vizier_attack(chess, failures)
	chess.free()
	if failures.size() > 0:
		for failure in failures:
			push_error(failure)
		quit(1)
	else:
		print("tamerlane vizier check tests passed")
		quit(0)


func _empty_board() -> Array:
	var board = []
	for _row in 10:
		var row = []
		for _col in 13:
			row.append(0)
		board.append(row)
	return board


func _has_square(moves: Array, square: Vector2) -> bool:
	for move in moves:
		if move.x == square.x and move.y == square.y:
			return true
	return false


func _test_king_cannot_step_onto_vizier_attack(chess, failures: Array) -> void:
	# White king (4, 4), black vizier (4, 6), black king (8, 6). White to move.
	chess.board = _empty_board()
	chess.white = true
	chess.board[4][4] = 6
	chess.board[4][6] = -13
	chess.board[8][6] = -6
	chess.white_king_pos = Vector2(4, 4)
	chess.black_king_pos = Vector2(8, 6)

	if not chess.is_in_check(Vector2(4, 5)):
		failures.append("is_in_check did not count the black vizier attacking (4, 5)")

	var moves = chess.get_moves(Vector2(4, 4))
	if _has_square(moves, Vector2(4, 5)):
		failures.append("king step from (4, 4) to (4, 5) was legal while a black vizier attacks that square")
	if not _has_square(moves, Vector2(4, 3)):
		failures.append("king step from (4, 4) to (4, 3) was rejected even though the vizier does not attack it")
