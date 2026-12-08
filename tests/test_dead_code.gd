extends SceneTree

func _initialize() -> void:
	var failures: Array = []
	_test_is_game_over_reads_the_board_argument(failures)
	_test_legal_moves_use_the_board_argument(failures)
	_test_stalemate_opens_the_draw_popup(failures)
	_test_checkmate_keeps_the_checkmate_popup(failures)
	_test_opponent_with_no_moves_does_not_end_the_game(failures)
	_test_mode_flags_are_not_write_only(failures)
	_test_pawn_attacks_diagonals_not_the_square_ahead(failures)
	if failures.size() > 0:
		for failure in failures:
			push_error(failure)
		quit(1)
	else:
		print("dead code tests passed")
		quit(0)


func _empty_board() -> Array:
	var board = []
	for _row in 8:
		var row = []
		for _col in 8:
			row.append(0)
		board.append(row)
	return board


func _playable_board() -> Array:
	return [
		[4, 2, 3, 5, 6, 3, 2, 4],
		[1, 1, 1, 1, 1, 1, 1, 1],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[-1, -1, -1, -1, -1, -1, -1, -1],
		[-4, -2, -3, -5, -6, -3, -2, -4],
	]


func _checkmate_board() -> Array:
	# White queen on e7, protected by the white king on e6. Black king on e8.
	var board = _empty_board()
	board[5][4] = 6
	board[6][4] = 5
	board[7][4] = -6
	return board


func _test_is_game_over_reads_the_board_argument(failures: Array) -> void:
	var chess_script = load("res://Standard/Standard_Scenes/standard_chess.gd")
	var chess = chess_script.new()
	var playable = _playable_board()
	var mate = _checkmate_board()
	chess.board = playable
	chess.white = false
	var live_before = chess.board.duplicate(true)
	var mate_over = chess.is_game_over(mate)
	var playable_over = chess.is_game_over(playable)
	if not mate_over:
		failures.append("checkmate board was judged still in play")
	if playable_over:
		failures.append("playable board was judged over")
	if mate_over == playable_over:
		failures.append("is_game_over gave the same answer for a mate and a playable board")
	if chess.board != live_before:
		failures.append("is_game_over replaced the live member board")
	chess.free()


func _has_piece_move(moves: Array, origin: Vector2, dest: Vector2) -> bool:
	for move in moves:
		var from = move.origin
		var to = move.destination
		if from.x == origin.x and from.y == origin.y and to.x == dest.x and to.y == dest.y:
			return true
	return false


func _test_legal_moves_use_the_board_argument(failures: Array) -> void:
	var chess_script = load("res://Standard/Standard_Scenes/standard_chess.gd")
	var ai_script = load("res://Standard/standard_chess_ai.gd")
	var chess = chess_script.new()
	var ai = ai_script.new()
	ai.set_control(chess)
	# On-screen: the white rook on a1 can slide, and the king is not in check.
	var live = _empty_board()
	live[0][0] = 4
	live[0][4] = 6
	live[7][7] = -6
	chess.board = live
	# Copied: a black rook checks the white king down the e-file. There is no white rook.
	var copied = _empty_board()
	copied[0][4] = 6
	copied[7][4] = -4
	copied[7][0] = -6
	var live_before = live.duplicate(true)
	var copied_before = copied.duplicate(true)
	var copied_moves = ai.get_all_legal_moves(copied, true)
	if not is_same(chess.board, live):
		failures.append("search left the controller pointing at the copied position")
	if chess.board != live_before:
		failures.append("search changed the on-screen board")
	if copied != copied_before:
		failures.append("search did not restore the copied position")
	if _has_piece_move(copied_moves, Vector2(0, 0), Vector2(3, 0)):
		failures.append("copied position was judged as the on-screen position, where the a1 rook can slide")
	if _has_piece_move(copied_moves, Vector2(0, 4), Vector2(1, 4)):
		failures.append("copied position was judged as the on-screen position, where the king is not in check")
	if not _has_piece_move(copied_moves, Vector2(0, 4), Vector2(0, 3)):
		failures.append("copied position did not allow the king to step off the checked file")
	var screen_moves = ai.get_all_legal_moves(live, true)
	if not _has_piece_move(screen_moves, Vector2(0, 0), Vector2(3, 0)):
		failures.append("on-screen rook lost a legal slide after the copied search")
	if chess.board != live_before:
		failures.append("search on the on-screen board did not restore it")
	ai.free()
	chess.free()


func _test_stalemate_opens_the_draw_popup(failures: Array) -> void:
	var chess_script = load("res://Standard/Standard_Scenes/standard_chess.gd")
	var chess = chess_script.new()
	var probe = PopupProbe.new()
	chess.ending_popup_instance = probe
	# Queen on c6. Moving it to c7 covers a7, b7, and b8 and leaves the black king on a8 with no move.
	var board = _empty_board()
	board[0][4] = 6
	board[5][2] = 5
	board[7][0] = -6
	chess.board = board
	chess.white = true
	chess.selected_piece = Vector2(5, 2)
	chess.moves = [Vector2(6, 2)]
	chess.set_move(6, 2)
	if probe.flags.size() != 1 or probe.flags[0] != true:
		failures.append("stalemate opened the checkmate popup")
	chess.free()


func _test_checkmate_keeps_the_checkmate_popup(failures: Array) -> void:
	var chess_script = load("res://Standard/Standard_Scenes/standard_chess.gd")
	var chess = chess_script.new()
	var probe = PopupProbe.new()
	chess.ending_popup_instance = probe
	# Queen on a7. Moving it to e7, protected by the king on e6, mates the black king on e8.
	var board = _empty_board()
	board[5][4] = 6
	board[6][0] = 5
	board[7][4] = -6
	chess.board = board
	chess.white = true
	chess.selected_piece = Vector2(6, 0)
	chess.moves = [Vector2(6, 4)]
	chess.set_move(6, 4)
	if probe.flags.size() != 1 or probe.flags[0] != false:
		failures.append("checkmate opened the draw popup")
	chess.free()


func _test_opponent_with_no_moves_does_not_end_the_game(failures: Array) -> void:
	var chess_script = load("res://Standard/Standard_Scenes/standard_chess.gd")
	var chess = chess_script.new()
	var probe = PopupProbe.new()
	chess.ending_popup_instance = probe
	# After White plays Kb1-a1 with White Pa2 and Black Kh8, Pa3, Nc3, White
	# has no legal moves, but it is Black's turn and Black can play Kg8.
	var board = _empty_board()
	board[0][1] = 6
	board[1][0] = 1
	board[7][7] = -6
	board[2][0] = -1
	board[2][2] = -2
	chess.board = board
	chess.white = true
	chess.white_king_pos = Vector2(0, 1)
	chess.black_king_pos = Vector2(7, 7)
	chess.selected_piece = Vector2(0, 1)
	chess.moves = [Vector2(0, 0)]
	chess.set_move(0, 0)
	if chess.white:
		failures.append("turn did not advance to black after Kb1-a1")
	if not chess.is_stalemate(true):
		failures.append("test setup expected white to have no legal moves after Kb1-a1")
	if chess.is_game_over(chess.board):
		failures.append("is_game_over ended the game when only the side that just moved had no legal moves")
	if not chess.is_game_over(chess.board, true):
		failures.append("is_game_over with white to move did not detect white stalemate")
	if chess.is_game_over(chess.board, false):
		failures.append("is_game_over with black to move ended the game while black had legal moves")
	if probe.flags.size() != 0:
		failures.append("game over popup opened when black still had legal moves")
	chess.free()


func _test_mode_flags_are_not_write_only(failures: Array) -> void:
	# Names are built so this file does not itself count as a read.
	var regular = "Play" + "Regular" + "Game"
	var tamerlane = "Play" + "Tamerlane" + "Game"
	for flag_name in [regular, tamerlane]:
		var uses = _count_uses(flag_name)
		if uses["writes"] > 0 and uses["reads"] == 0:
			failures.append(flag_name + " is written and never read")


func _count_uses(flag_name: String) -> Dictionary:
	var writes = 0
	var reads = 0
	var files: Array = []
	_collect_sources("res://", files)
	for path in files:
		var text = FileAccess.get_file_as_string(path)
		if text == "":
			continue
		for raw_line in text.split("\n"):
			var line = raw_line.replace("\r", "")
			var hash = line.find("#")
			if hash >= 0:
				line = line.substr(0, hash)
			var from = 0
			while true:
				var idx = line.find(flag_name, from)
				if idx < 0:
					break
				var after = idx + flag_name.length()
				var before_ok = idx == 0 or not _is_ident_char(line.substr(idx - 1, 1))
				var after_ok = after >= line.length() or not _is_ident_char(line.substr(after, 1))
				if before_ok and after_ok:
					if _is_write(line, idx, after):
						writes += 1
					else:
						reads += 1
				from = after
	return {"writes": writes, "reads": reads}


func _collect_sources(dir_path: String, acc: Array) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for entry in dir.get_directories():
		if entry.begins_with("."):
			continue
		_collect_sources(dir_path.path_join(entry), acc)
	for entry in dir.get_files():
		if not (entry.ends_with(".gd") or entry.ends_with(".tscn")):
			continue
		var path = dir_path.path_join(entry)
		if path.ends_with("test_dead_code.gd"):
			continue
		acc.append(path)


func _is_write(line: String, idx: int, after: int) -> bool:
	var prefix = line.substr(0, idx).strip_edges()
	if prefix == "var" or prefix == "const" or prefix.ends_with(" var") or prefix.ends_with(" const"):
		return true
	var i = after
	while i < line.length() and (line.substr(i, 1) == " " or line.substr(i, 1) == "\t"):
		i += 1
	if i >= line.length():
		return false
	var ch = line.substr(i, 1)
	var nxt = ""
	if i + 1 < line.length():
		nxt = line.substr(i + 1, 1)
	if ch == "=" and nxt != "=":
		return true
	if ch == ":" and nxt == "=":
		return true
	if nxt == "=" and (ch == "+" or ch == "-" or ch == "*" or ch == "/" or ch == "%"):
		return true
	return false


func _is_ident_char(ch: String) -> bool:
	if ch.length() != 1:
		return false
	var code = ch.unicode_at(0)
	return (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or ch == "_"


func _empty_state() -> Array:
	var state = []
	for _row in 8:
		var row = []
		for _col in 8:
			row.append(null)
		state.append(row)
	return state


func _has_square(moves: Array, row: int, col: int) -> bool:
	for move in moves:
		if move[0] == row and move[1] == col:
			return true
	return false


func _test_pawn_attacks_diagonals_not_the_square_ahead(failures: Array) -> void:
	var war_script = load("res://TotalWar/TotalWarScripts/TotalWar.gd")
	var war = war_script.new()
	_check_pawn_attack(war, Global.Player.WHITE, 4, 3, failures)
	_check_pawn_attack(war, Global.Player.BLACK, 4, 3, failures)
	war.free()


func _check_pawn_attack(war, color, row: int, col: int, failures: Array) -> void:
	var direction = -1
	var label = "white"
	if color != Global.Player.WHITE:
		direction = 1
		label = "black"
	var ahead_row = row + direction
	var state = _empty_state()
	state[row][col] = {"type": "Pawn", "color": color}
	var enemy = Global.Player.BLACK
	if color == Global.Player.BLACK:
		enemy = Global.Player.WHITE
	# One diagonal holds an enemy piece. The other diagonal, and the square
	# ahead, stay empty. Both diagonals are attacks. The square ahead is not.
	state[ahead_row][col - 1] = {"type": "Knight", "color": enemy}
	war.board_state = state
	var defender = enemy
	if war.is_square_attacked(ahead_row, col, defender):
		failures.append(label + " pawn attacks the empty square ahead")
	if not war.is_square_attacked(ahead_row, col - 1, defender):
		failures.append(label + " pawn does not attack the diagonal it can capture")
	if not war.is_square_attacked(ahead_row, col + 1, defender):
		failures.append(label + " pawn does not attack the empty diagonal")
	var moves = war.get_pawn_moves(row, col, color)
	if not _has_square(moves, ahead_row, col):
		failures.append(label + " pawn move list dropped the square ahead")
	if not _has_square(moves, ahead_row, col - 1):
		failures.append(label + " pawn move list dropped a real diagonal capture")
	if _has_square(moves, ahead_row, col + 1):
		failures.append(label + " pawn move list captured an empty diagonal")


class PopupProbe:
	var flags: Array = []
	func show_popup(_loser, is_draw: bool) -> void:
		flags.append(is_draw)
