extends Control

const GRASS = preload("res://assets/game/grass.png")
const ROAD_END = preload("res://assets/game/road-end.png")

const ROCK = preload("res://assets/game/rock.png")
const CELL = preload("res://scenes/cell.tscn")

const NORTH = 1
const EAST = 2
const SOUTH = 4
const WEST = 8

const OPPOSITE = {
	NORTH: SOUTH,
	EAST : WEST,
	SOUTH : NORTH,
	WEST : EAST,
}

const LEVELS = [
	["...", "M.T", "..."],
	["....", ".R.T", "....", "M..."],
	["....", ".RR.", ".R.T", "M.R."],
	[".....", ".RRR.", "...R.", ".R.RT", "MR..."],
	["...R.", ".R.R.", ".R.R.", ".R...", "M...T"],
	["......", "..R..R", "R..R.R", ".R.R..", "....R.", "M....T"],
]

static var current_level = 0

var grid_size = 3
var start_cell = 0
var end_cell = 0
var grid_cells = []

@onready var start_point: TextureRect = $StartCell
@onready var end_point: TextureRect = $EndCell

var paths = {}

const DIRECTIONS = {
	NORTH: Vector2i(0, -1),
	EAST: Vector2i(1, 0),
	SOUTH: Vector2i(0, 1),
	WEST: Vector2i(-1, 0),
}

@onready var grid = $BoardCenter/PuzzleGrid

var level_complete: bool = false

const TITLE_ROADS = {
	"StraightButton" : 10, #west + east = 10
	"BendButton": 3, # north + east = 3
	"TButton": 7, #north + east + south = 7
	"CrossButton":15, #n +e + w+ s = 15
	"BridgeButton":10  #west + east = 10
}

var selected_tile: TextureButton = null
var selected_rotation: float = 0.0

@onready var tile_buttons = [
	$TileTray/StraightButton,
	$TileTray/BendButton,
	$TileTray/TButton,
	$TileTray/CrossButton,
	$TileTray/BridgeButton
]

func _ready() -> void:
	for button in tile_buttons:
		button.pivot_offset = button.custom_minimum_size / 2.0
		button.pressed.connect(_on_tile_pressed.bind(button))
		
	make_level()

	await get_tree().process_frame
	place_road_end(start_cell)
	place_road_end(end_cell)
	put_on_cell(start_point, start_cell)
	put_on_cell(end_point, end_cell)

func _on_tile_pressed(button: TextureButton) -> void:
	
	if selected_tile == button:
		selected_rotation += 90.0
		
		if selected_rotation >= 360.0:
			selected_rotation = 0.0
			
	else:
		if selected_tile != null:
			selected_tile.self_modulate = Color.WHITE
			selected_tile.rotation_degrees = 0.0
			
		selected_tile = button
		selected_rotation = 0.0
			
	selected_tile.self_modulate = Color.YELLOW
	selected_tile.rotation_degrees = selected_rotation

	print("This is the tile selected: ", selected_tile.name)
	print("Rotated: ", selected_rotation)
	
func _on_cell_clicked(event: InputEvent, cell: TextureRect) -> void:
	if level_complete or cell.texture in [ROAD_END, ROCK]:
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			if selected_tile != null:
				cell.texture = selected_tile.texture_normal
				cell.rotation_degrees = selected_rotation

				print("Tile placed in: ", cell.name)

				selected_tile.self_modulate = Color.WHITE
				selected_tile.rotation_degrees = 0.0
				print("Roads: ", get_cell_roads(cell))
				check_neighbour(cell)
				check_road()

				selected_tile = null
				selected_rotation = 0.0

			elif cell.texture != GRASS:
				cell.rotation_degrees = roundi(cell.rotation_degrees + 90.0) % 360
				print("Road connections after rotation: ", get_cell_roads(cell))
				print("Cell rotated: ", cell.name, " to ", roundi(cell.rotation_degrees))
				check_neighbour(cell)
				check_road()

func get_cell_roads(cell: TextureRect) -> int:
	var roads = 0
	
	if cell.texture == ROAD_END:
		roads = EAST
	
	for button in tile_buttons:
		if cell.texture == button.texture_normal:
			roads = TITLE_ROADS[button.name]
			break
	var turns = roundi(cell.rotation_degrees / 90.0)
	
	for i in range(turns):
		roads = ((roads << 1) | (roads >> 3)) & 15
		
	return roads
	
func check_neighbour(cell: TextureRect) -> void:
	var index = grid_cells.find(cell)
	if index == -1:
		return
		
	var roads = get_cell_roads(cell)

	var row = int(index / grid_size)
	var col = index % grid_size

	var directions = DIRECTIONS

	for direction in directions:
		if (roads & direction) != 0:
			var offset = directions[direction]

			var next_row = row + offset.y
			var next_col = col + offset.x

			if next_row < 0 or next_row >= grid_size:
				continue

			if next_col < 0 or next_col >= grid_size:
				continue

			var neighbour_index = next_row * grid_size + next_col
			var neighbour = grid_cells[neighbour_index]

			if is_tile(neighbour):

				var neighbour_roads = get_cell_roads(neighbour)

				if (neighbour_roads & OPPOSITE[direction]) != 0:
					print("VALID: ", cell.name, " connects to ", neighbour.name)
				else:
					print("BROKEN ROAD: ", cell.name, " does not connect to ", neighbour.name)
			
func is_tile(cell: TextureRect) -> bool:
	if cell.texture == ROAD_END:
		return true
	
	for button in tile_buttons:
		if cell.texture == button.texture_normal:
			return true
	return false

func find_road() -> Array:
	
	var to_visit = [start_cell]
	var visited = []
	paths = {start_cell: [start_cell]}

	while not to_visit.is_empty():
		var index = to_visit.pop_front()

		if index in visited:
			continue

		visited.append(index)

		var roads = get_cell_roads(grid_cells[index])

		for direction in DIRECTIONS:
			if (roads & direction) == 0:
				continue

			var next_row = int(index / grid_size) + DIRECTIONS[direction].y
			var next_col = index % grid_size + DIRECTIONS[direction].x

			if next_row < 0 or next_row >= grid_size:
				continue

			if next_col < 0 or next_col >= grid_size:
				continue

			var next_index = next_row * grid_size + next_col
			var next_roads = get_cell_roads(grid_cells[next_index])

			if (next_roads & OPPOSITE[direction]) != 0:
				to_visit.append(next_index)
				if not paths.has(next_index):
					paths[next_index] = paths[index] + [next_index]

	return visited

func check_road() -> void:
	var road = find_road()

	if end_cell in road:
		level_complete = true
		print("SUCCESS")
		animation(paths[end_cell])
	else:
		print("ERROR: The road does not reach the town yet")

func place_road_end(index: int) -> void:
	grid_cells[index].texture = ROAD_END
	grid_cells[index].rotation_degrees = 270.0
	
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
		
func animation(road: Array) -> void:
	var tween = create_tween()
	for index in road:
		tween.tween_property(start_point, "global_position", get_spot(index, start_point), 0.4)

	await tween.finished
	next_level()
	
func make_level() -> void:
	var map = LEVELS[current_level]
	grid_size = map.size()
	grid.columns = grid_size
	var cell_size = 552 / grid_size - 4

	for letter in "".join(map):
		var cell = CELL.instantiate()
		cell.custom_minimum_size = Vector2(cell_size, cell_size)
		cell.pivot_offset = cell.custom_minimum_size / 2.0
		cell.gui_input.connect(_on_cell_clicked.bind(cell))
		grid.add_child(cell)
		grid_cells.append(cell)
		cell.name = "Cell" + str(grid_cells.size())

		if letter == "M":
			start_cell = grid_cells.size() - 1
		elif letter == "T":
			end_cell = grid_cells.size() - 1
		elif letter == "R":
			cell.texture = ROCK

	print("LEVEL ", current_level + 1)


func get_spot(index: int, picture: TextureRect) -> Vector2:
	var cell = grid_cells[index]
	return grid.global_position + cell.position + (cell.size - picture.size) / 2.0


func put_on_cell(picture: TextureRect, index: int) -> void:
	picture.size = grid_cells[index].size * 0.7
	picture.global_position = get_spot(index, picture)


func next_level() -> void:
	if current_level + 1 < LEVELS.size():
		current_level += 1
		get_tree().reload_current_scene()
	else:
		print("YOU FINISHED ALL THE LEVELS!")
