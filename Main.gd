class_name Main
extends Control

@export var tile_scene: PackedScene

const GRID_SIZE: int = 4
const TILE_SIZE: int = 90
const TILE_MARGIN: int = 10

var grid: Array = []
var score: int = 0
var game_over: bool = false

var swipe_start: Vector2 = Vector2.ZERO
const SWIPE_THRESHOLD: float = 30.0

@onready var grid_container: GridContainer = $UI/GridBg/GridContainer
@onready var tiles_container: Control = $UI/GridBg/Tiles
@onready var score_label: Label = $UI/Header/ScoreBox/ScoreLabel
@onready var game_over_panel: ColorRect = $UI/GridBg/GameOverPanel

func _ready() -> void:
	if has_node("/root/GameLogger"):
		get_node("/root/GameLogger").info("Main scene _ready started")
	randomize()
	init_grid_bg()
	start_game()
	if has_node("/root/GameLogger"):
		get_node("/root/GameLogger").info("Main scene _ready finished")

func init_grid_bg() -> void:
	for i in range(GRID_SIZE * GRID_SIZE):
		var bg_cell: ColorRect = ColorRect.new()
		bg_cell.custom_minimum_size = Vector2(TILE_SIZE, TILE_SIZE)
		bg_cell.color = Color("#cdc1b4")
		grid_container.add_child(bg_cell)

func start_game() -> void:
	score = 0
	game_over = false
	game_over_panel.hide()
	update_score()
	
	for child in tiles_container.get_children():
		child.queue_free()
		
	grid.clear()
	for x in range(GRID_SIZE):
		var col: Array = []
		for y in range(GRID_SIZE):
			col.append(null)
		grid.append(col)
		
	spawn_tile()
	spawn_tile()

func spawn_tile() -> void:
	var empty_cells: Array[Vector2] = []
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			if grid[x][y] == null:
				empty_cells.append(Vector2(x, y))
				
	if empty_cells.is_empty():
		return
		
	var pos: Vector2 = empty_cells[randi() % empty_cells.size()]
	var tile: Tile = tile_scene.instantiate() as Tile
	tiles_container.add_child(tile)
	
	tile.value = 2 if randf() < 0.9 else 4
	tile.grid_pos = pos
	tile.move_to(get_pixel_pos(pos), false)
	
	grid[pos.x][pos.y] = tile
	
	# Small pop animation
	tile.scale = Vector2(0.1, 0.1)
	tile.pivot_offset = Vector2(TILE_SIZE/2.0, TILE_SIZE/2.0)
	var tween: Tween = create_tween()
	tween.tween_property(tile, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func get_pixel_pos(grid_pos: Vector2) -> Vector2:
	return Vector2(
		10 + grid_pos.x * (TILE_SIZE + TILE_MARGIN),
		10 + grid_pos.y * (TILE_SIZE + TILE_MARGIN)
	)

func _input(event: InputEvent) -> void:
	var logger = get_node_or_null("/root/GameLogger")
	
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		if logger: logger.info("Key event received: keycode " + str(event.keycode))

	if game_over:
		return
		
	# Handle swipe (Touch or Emulated Mouse)
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed:
			swipe_start = event.position
		else:
			var swipe_end = event.position
			var swipe_dir = swipe_end - swipe_start
			if swipe_dir.length() > SWIPE_THRESHOLD:
				if abs(swipe_dir.x) > abs(swipe_dir.y):
					if swipe_dir.x > 0:
						if logger: logger.info("Swipe: right detected")
						move_tiles(Vector2(1, 0))
					else:
						if logger: logger.info("Swipe: left detected")
						move_tiles(Vector2(-1, 0))
				else:
					if swipe_dir.y > 0:
						if logger: logger.info("Swipe: down detected")
						move_tiles(Vector2(0, 1))
					else:
						if logger: logger.info("Swipe: up detected")
						move_tiles(Vector2(0, -1))
				get_viewport().set_input_as_handled()
				return
		
	# Handle Keyboard
	if event.is_action_pressed("ui_up", true):
		if logger: logger.info("Input: ui_up detected")
		move_tiles(Vector2(0, -1))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down", true):
		if logger: logger.info("Input: ui_down detected")
		move_tiles(Vector2(0, 1))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left", true):
		if logger: logger.info("Input: ui_left detected")
		move_tiles(Vector2(-1, 0))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right", true):
		if logger: logger.info("Input: ui_right detected")
		move_tiles(Vector2(1, 0))
		get_viewport().set_input_as_handled()

func move_tiles(dir: Vector2) -> void:
	var logger = get_node_or_null("/root/GameLogger")
	if logger: logger.info("move_tiles called with dir: " + str(dir))
	var moved: bool = false
	var merged_this_turn: Array[Tile] = []
	
	var start_x: int = 0 if dir.x <= 0 else GRID_SIZE - 1
	var end_x: int = GRID_SIZE if dir.x <= 0 else -1
	var step_x: int = 1 if dir.x <= 0 else -1
	
	var start_y: int = 0 if dir.y <= 0 else GRID_SIZE - 1
	var end_y: int = GRID_SIZE if dir.y <= 0 else -1
	var step_y: int = 1 if dir.y <= 0 else -1
	
	if logger: logger.info("Iteration bounds - X: %d to %d (step %d), Y: %d to %d (step %d)" % [start_x, end_x, step_x, start_y, end_y, step_y])
	
	for x in range(start_x, end_x, step_x):
		for y in range(start_y, end_y, step_y):
			var tile: Tile = grid[x][y] as Tile
			if tile == null:
				continue
				
			if logger: logger.info("Processing tile at grid pos (%d, %d) with value %d" % [x, y, tile.value])
			var current_pos: Vector2 = Vector2(x, y)
			var next_pos: Vector2 = current_pos + dir
			var target_pos: Vector2 = current_pos
			
			while is_valid_pos(next_pos) and grid[next_pos.x][next_pos.y] == null:
				target_pos = next_pos
				next_pos += dir
				
			var merge_target: Tile = null
			if is_valid_pos(next_pos):
				var next_tile: Tile = grid[next_pos.x][next_pos.y] as Tile
				if next_tile != null and next_tile.value == tile.value and not next_tile in merged_this_turn:
					merge_target = next_tile
			
			if merge_target:
				if logger: logger.info("Tile merging from (%d, %d) to (%d, %d)" % [current_pos.x, current_pos.y, merge_target.grid_pos.x, merge_target.grid_pos.y])
				grid[current_pos.x][current_pos.y] = null
				tile.grid_pos = merge_target.grid_pos
				tile.move_to(get_pixel_pos(merge_target.grid_pos))
				
				# Actually we keep merge_target in grid, but update its value
				merge_target.value *= 2
				score += merge_target.value
				update_score()
				merged_this_turn.append(merge_target)
				
				# Destroy the moving tile after animation
				var tween: Tween = create_tween()
				tween.tween_interval(0.1)
				tween.tween_callback(tile.queue_free)
				
				# Pop animation on merged tile
				var merge_tween: Tween = create_tween()
				merge_tween.tween_interval(0.1)
				merge_tween.tween_property(merge_target, "scale", Vector2(1.1, 1.1), 0.05)
				merge_tween.tween_property(merge_target, "scale", Vector2.ONE, 0.05)
				
				moved = true
			elif target_pos != current_pos:
				if logger: logger.info("Tile moving from (%d, %d) to target pos (%d, %d)" % [current_pos.x, current_pos.y, target_pos.x, target_pos.y])
				grid[current_pos.x][current_pos.y] = null
				grid[target_pos.x][target_pos.y] = tile
				tile.grid_pos = target_pos
				tile.move_to(get_pixel_pos(target_pos))
				moved = true
				
	if moved:
		if logger: logger.info("Move successful, spawning new tile.")
		spawn_tile()
		check_game_over()
	else:
		if logger: logger.info("No tiles could be moved in this direction.")

func is_valid_pos(pos: Vector2) -> bool:
	return pos.x >= 0 and pos.x < GRID_SIZE and pos.y >= 0 and pos.y < GRID_SIZE

func update_score() -> void:
	score_label.text = "Score: " + str(score)

func _on_restart_btn_pressed() -> void:
	start_game()

func check_game_over() -> void:
	var empty: bool = false
	var can_merge: bool = false
	
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			if grid[x][y] == null:
				empty = true
			else:
				var v: int = (grid[x][y] as Tile).value
				if x < GRID_SIZE - 1 and grid[x+1][y] != null and (grid[x+1][y] as Tile).value == v:
					can_merge = true
				if y < GRID_SIZE - 1 and grid[x][y+1] != null and (grid[x][y+1] as Tile).value == v:
					can_merge = true
					
	if not empty and not can_merge:
		game_over = true
		game_over_panel.show()
