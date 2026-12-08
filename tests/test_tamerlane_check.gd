extends SceneTree

func _initialize() -> void:
	var tamerlane_script = load("res://Tamerlane/Scenes/tamerlane_chess.gd")
	var chess = tamerlane_script.new()
	var failures: Array = []
	_test_vizier_blocks_king_step_issue_2(chess, failures)
	_test_general_check_filters_other_moves(chess, failures)
	_test_elephant_unblocked_and_blocked(chess, failures)
	_test_camel_leap_check(chess, failures)
	_test_war_engine_unblocked_and_blocked(chess, failures)
	_test_picket_range_and_blocking(chess, failures)
	_test_giraffe_unblocked_and_blocked(chess, failures)
	_test_white_tamerlane_pieces_check_black_king(chess, failures)
	_test_all_tamerlane_pieces_match_capture_geometry(chess, failures)
	_test_citadel_and_stalemate_and_ai(chess, failures)
	_test_ai_king_swap_and_endings(chess, failures)
	chess.free()
	if failures.size() > 0:
		for failure in failures:
			push_error(failure)
		quit(1)
	else:
		print("tamerlane check tests passed")
		quit(0)


func _empty_board() -> Array:
	var board = []
	for _row in range(10):
		var row = []
		for _col in range(13):
			row.append(0)
		board.append(row)
	return board


func _reset_position(chess, is_white_turn: bool, w_king: Vector2, b_king: Vector2) -> void:
	chess.board = _empty_board()
	chess.white = is_white_turn
	chess.white_king_pos = w_king
	chess.black_king_pos = b_king
	chess.white_king_switch_used = true
	chess.black_king_switch_used = true
	chess.board[w_king.x][w_king.y] = 6
	chess.board[b_king.x][b_king.y] = -6


func _has_square(moves: Array, square: Vector2) -> bool:
	for move in moves:
		if move.x == square.x and move.y == square.y:
			return true
	return false


func _test_vizier_blocks_king_step_issue_2(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[4][6] = -13

	if chess.is_in_check(Vector2(4, 4)):
		failures.append("white king at (4, 4) should not be in check from black vizier at (4, 6)")

	var moves = chess.get_moves(Vector2(4, 4))
	if _has_square(moves, Vector2(4, 5)):
		failures.append("white king was allowed to step from (4, 4) onto (4, 5) attacked by black vizier at (4, 6)")
	if not _has_square(moves, Vector2(4, 3)):
		failures.append("white king was blocked from safe square (4, 3) with black vizier at (4, 6)")
	if not _has_square(moves, Vector2(3, 5)):
		failures.append("white king was blocked from diagonal square (3, 5) not attacked by black vizier at (4, 6)")


func _test_general_check_filters_other_moves(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[5][5] = -12
	chess.board[5][1] = 4

	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("black general at (5, 5) did not put white king at (4, 4) in check")

	var rook_moves = chess.get_moves(Vector2(5, 1))
	if _has_square(rook_moves, Vector2(5, 2)):
		failures.append("white rook was allowed to ignore check from black general at (5, 5)")
	if not _has_square(rook_moves, Vector2(5, 5)):
		failures.append("white rook was not allowed to capture checking black general at (5, 5)")

	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[4][5] = -12
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("black general at orthogonal square (4, 5) should not check king at (4, 4)")


func _test_elephant_unblocked_and_blocked(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[6][6] = -7

	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("unblocked black elephant at (6, 6) did not check white king at (4, 4)")

	chess.board[5][5] = 1
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("blocked black elephant at (6, 6) with blocker at (5, 5) should not check white king at (4, 4)")


func _test_camel_leap_check(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[7][5] = -8
	chess.board[5][4] = 1
	chess.board[6][4] = 1
	chess.board[6][5] = 1

	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("black camel at (7, 5) did not check white king at (4, 4)")

	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[7][6] = -8
	var king_moves = chess.get_moves(Vector2(4, 4))
	if _has_square(king_moves, Vector2(4, 5)):
		failures.append("white king stepped onto (4, 5) attacked by black camel at (7, 6)")


func _test_war_engine_unblocked_and_blocked(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[4][6] = -9

	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("unblocked black war engine at (4, 6) did not check white king at (4, 4)")

	chess.board[4][5] = 1
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("blocked black war engine at (4, 6) with blocker at (4, 5) should not check white king at (4, 4)")


func _test_picket_range_and_blocking(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[5][5] = -10
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("black picket at adjacent diagonal (5, 5) should not check white king at (4, 4)")

	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 6))
	chess.board[7][7] = -10
	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("unblocked black picket at (7, 7) did not check white king at (4, 4)")

	chess.board[6][6] = 1
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("blocked black picket at (7, 7) with blocker at (6, 6) should not check white king at (4, 4)")


func _test_giraffe_unblocked_and_blocked(chess, failures: Array) -> void:
	# Black giraffe at (8, 5) steps diagonally to (7, 4), then 3 squares down to (4, 4)
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 10))
	chess.board[8][5] = -11
	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("unblocked black giraffe at (8, 5) did not check white king at (4, 4)")

	# Block the orthogonal slide
	chess.board[6][4] = 1
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("black giraffe at (8, 5) blocked at (6, 4) should not check white king at (4, 4)")

	# Block the diagonal intermediate square (7, 4)
	chess.board[6][4] = 0
	chess.board[7][4] = 1
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("black giraffe at (8, 5) blocked at diagonal square (7, 4) should not check white king at (4, 4)")

	# Giraffe at (5, 6) steps diagonally to (4, 7), then 3 squares left to (4, 4)
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 10))
	chess.board[5][6] = -11
	if not chess.is_in_check(Vector2(4, 4)):
		failures.append("unblocked black giraffe at (5, 6) did not check white king at (4, 4)")

	# Giraffe at (7, 5) with (8, 4) blocked only has (6, 4) at distance 2 (too close)
	_reset_position(chess, true, Vector2(4, 4), Vector2(8, 10))
	chess.board[7][5] = -11
	chess.board[8][4] = 1
	if chess.is_in_check(Vector2(4, 4)):
		failures.append("black giraffe at (7, 5) with (8, 4) blocked should not check white king at (4, 4) from distance 2")


func _test_white_tamerlane_pieces_check_black_king(chess, failures: Array) -> void:
	var cases = [
		{"piece": 13, "pos": Vector2(4, 5), "name": "white vizier"},
		{"piece": 12, "pos": Vector2(5, 5), "name": "white general"},
		{"piece": 7, "pos": Vector2(6, 6), "name": "white elephant"},
		{"piece": 8, "pos": Vector2(7, 5), "name": "white camel"},
		{"piece": 9, "pos": Vector2(4, 6), "name": "white war engine"},
		{"piece": 10, "pos": Vector2(7, 7), "name": "white picket"},
		{"piece": 11, "pos": Vector2(8, 5), "name": "white giraffe"},
	]
	for c in cases:
		_reset_position(chess, false, Vector2(1, 1), Vector2(4, 4))
		chess.board[c["pos"].x][c["pos"].y] = c["piece"]
		if not chess.is_in_check(Vector2(4, 4)):
			failures.append("%s at %s did not check black king at (4, 4)" % [c["name"], str(c["pos"])])


func _test_all_tamerlane_pieces_match_capture_geometry(chess, failures: Array) -> void:
	var attacker_pos = Vector2(5, 6)
	var black_king = Vector2(9, 11)
	for piece_code in [-7, -8, -9, -10, -11, -12, -13]:
		for row in range(10):
			for col in range(13):
				var sq = Vector2(row, col)
				if not chess.is_valid_position(sq):
					continue
				if sq == attacker_pos or sq == black_king:
					continue
				if abs(sq.x - black_king.x) <= 1 and abs(sq.y - black_king.y) <= 1:
					continue

				# Ask move generator whether the black piece on attacker_pos can capture white king at sq
				_reset_position(chess, false, sq, black_king)
				chess.board[attacker_pos.x][attacker_pos.y] = piece_code
				var attacker_moves = chess.get_moves(attacker_pos)
				var can_capture = _has_square(attacker_moves, sq)

				# Ask is_in_check from white's perspective at sq
				chess.white = true
				var in_check = chess.is_in_check(sq)
				if in_check != can_capture:
					failures.append(
						"piece %d at %s vs white king at %s: is_in_check=%s but capture=%s"
						% [piece_code, str(attacker_pos), str(sq), str(in_check), str(can_capture)]
					)
					return


func _test_citadel_and_stalemate_and_ai(chess, failures: Array) -> void:
	_reset_position(chess, true, Vector2(8, 12), Vector2(8, 6))
	if chess.citadel_winner() != 1:
		failures.append("white king on (8, 12) did not win by citadel")
	_reset_position(chess, false, Vector2(1, 6), Vector2(1, 0))
	if chess.citadel_winner() != -1:
		failures.append("black king on (1, 0) did not win by citadel")

	_reset_position(chess, false, Vector2(1, 1), Vector2(4, 4))
	chess.board[4][5] = 13
	chess.white = false
	var choice = chess.choose_ai_move()
	if choice == null:
		failures.append("black AI found no move")
	elif choice["dest"] != Vector2(4, 5):
		failures.append("black AI did not capture the vizier on (4, 5)")


func _test_ai_king_swap_and_endings(chess, failures: Array) -> void:
	# Black king at (9, 1) has no normal step; friendly pawn at (0, 10) cannot move.
	# With black_king_switch_used == false, swapping with (0, 10) is Black's only legal move.
	_reset_position(chess, false, Vector2(1, 1), Vector2(9, 1))
	chess.black_king_switch_used = false
	chess.game_over = false
	chess.board[8][5] = 4
	chess.board[5][2] = 4
	chess.board[0][10] = -1
	if chess.is_stalemate():
		failures.append("black should not be in stalemate while king swap to (0, 10) is legal")
	var swap_choice = chess.choose_ai_move()
	if swap_choice == null:
		failures.append("black AI stalled when king swap was its only legal move")
	elif swap_choice["origin"] != Vector2(9, 1) or swap_choice["dest"] != Vector2(0, 10):
		failures.append("black AI did not select the only legal king swap move")
	else:
		chess.make_ai_move()
		if chess.board[0][10] != -6 or chess.board[9][1] != -1:
			failures.append("king swap did not preserve both pieces on the board")
		if chess.black_king_pos != Vector2(0, 10):
			failures.append("king swap did not update black_king_pos")
		if not chess.black_king_switch_used:
			failures.append("king swap did not mark black_king_switch_used")
		if not chess.white:
			failures.append("black AI king swap did not advance turn to white")

	# Opening Tamerlane's AI button must preserve an existing two-player setting.
	var game_settings = get_root().get_node_or_null("GameSettings")
	if game_settings == null:
		failures.append("GameSettings autoload not found on SceneTree root")
	else:
		var prev_single_player = game_settings.is_single_player
		game_settings.is_single_player = false
		chess._add_ai_button()
		if game_settings.is_single_player:
			failures.append("_add_ai_button overwrote GameSettings.is_single_player")
		game_settings.is_single_player = prev_single_player

	# Surrounded king with no adjacent empty/enemy squares still gets valid swap moves.
	_reset_position(chess, false, Vector2(1, 1), Vector2(9, 1))
	chess.black_king_switch_used = false
	chess.board[9][2] = -1
	chess.board[8][1] = -1
	chess.board[8][2] = -1
	var surrounded_moves = chess.get_moves(Vector2(9, 1))
	if not _has_square(surrounded_moves, Vector2(8, 2)):
		failures.append("surrounded black king did not get legal swap move")
	if chess.board[9][1] != -6:
		failures.append("get_king_moves did not restore king square after swap generation")

	# Citadel entry via set_move finishes the game for the winning side.
	var citadel_probe = PopupProbe.new()
	chess.ending_popup = citadel_probe
	_reset_position(chess, true, Vector2(8, 11), Vector2(1, 6))
	chess.game_over = false
	chess.selected_piece = Vector2(8, 11)
	chess.moves = chess.get_moves(chess.selected_piece)
	chess.set_move(8, 12)
	if not chess.game_over:
		failures.append("white king entering black citadel did not set game_over")
	if citadel_probe.calls.size() != 1 or citadel_probe.calls[0]["is_draw"] != false:
		failures.append("white citadel win did not trigger winner popup")
	chess.ending_popup = null

	# Stalemate without check finishes as a draw popup and sets game_over.
	var probe = PopupProbe.new()
	chess.ending_popup = probe
	_reset_position(chess, true, Vector2(1, 1), Vector2(9, 1))
	chess.game_over = false
	chess.board[8][5] = 4
	chess.board[5][3] = 4
	chess.selected_piece = Vector2(5, 3)
	chess.moves = chess.get_moves(chess.selected_piece)
	chess.set_move(5, 2)
	if not chess.game_over:
		failures.append("stalemate did not set game_over")
	if probe.calls.size() != 1 or probe.calls[0]["is_draw"] != true:
		failures.append("stalemate did not trigger draw popup")
	chess.ending_popup = null


class PopupProbe:
	var calls: Array = []
	func show_popup(loser, is_draw: bool) -> void:
		calls.append({"loser": loser, "is_draw": is_draw})
