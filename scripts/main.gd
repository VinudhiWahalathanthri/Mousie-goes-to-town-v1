extends Control

const GRASS = preload("res://assets/game/grass.png")
const ROAD_END = preload("res://assets/game/road-end.png")
const ROCK = preload("res://assets/game/rock.png")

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

@onready var start_point: TextureRect = $StartPoint
@onready var end_point: TextureRect = $EndPoint

@export var START_CELL = 3
@export var END_CELL = 5
@export var road_ends: Dictionary[int, int] = {3: 270, 5: 270}
@export var river_cells: Array[int] = []
@export_file("*.tscn") var next_level = ""

@onready var grid_size = $BoardCenter/PuzzleGrid.columns
var paths = {}

const DIRECTIONS = {
	NORTH: Vector2i(0, -1),
	EAST: Vector2i(1, 0),
	SOUTH: Vector2i(0, 1),
	WEST: Vector2i(-1, 0),
}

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

@onready var grid_cells = $BoardCenter/PuzzleGrid.get_children()

func _ready() -> void:
	for button in tile_buttons:
		button.pivot_offset = button.custom_minimum_size / 2.0
		button.pressed.connect(_on_tile_pressed.bind(button))
		
	for cell in grid_cells:
		cell.pivot_offset = cell.custom_minimum_size / 2.0
		cell.gui_input.connect(_on_cell_clicked.bind(cell))
		
	await get_tree().process_frame
	place_road_end(START_CELL)
	place_road_end(END_CELL)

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
	if level_complete or cell == grid_cells[START_CELL] or cell == grid_cells[END_CELL]:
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

	var row = int(index / 3)
	var col = index % 3

	var directions = DIRECTIONS

	for direction in directions:
		if (roads & direction) != 0:
			var offset = directions[direction]

			var next_row = row + offset.y
			var next_col = col + offset.x

			if next_row < 0 or next_row >= 3:
				continue

			if next_col < 0 or next_col >= 3:
				continue

			var neighbour_index = next_row * 3 + next_col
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
	
	var to_visit = [START_CELL]
	var visited = []

	while not to_visit.is_empty():
		var index = to_visit.pop_front()

		if index in visited:
			continue

		visited.append(index)

		var roads = get_cell_roads(grid_cells[index])

		for direction in DIRECTIONS:
			if (roads & direction) == 0:
				continue

			var next_row = int(index / 3) + DIRECTIONS[direction].y
			var next_col = index % 3 + DIRECTIONS[direction].x

			if next_row < 0 or next_row >= 3:
				continue

			if next_col < 0 or next_col >= 3:
				continue

			var next_index = next_row * 3 + next_col
			var next_roads = get_cell_roads(grid_cells[next_index])

			if (next_roads & OPPOSITE[direction]) != 0:
				to_visit.append(next_index)

	return visited

func check_road() -> void:
	if not is_tile(grid_cells[START_CELL]):
		print("ERROR: Mousie has no road to start on!")
		return

	var road = find_road()

	if END_CELL in road:
		level_complete = true
		print("SUCCESS")
		animation(road)
	else:
		var last_cell = grid_cells[road.back()]
		print("ERROR")
		

func place_road_end(index: int) -> void:
	grid_cells[index].texture = ROAD_END
	grid_cells[index].rotation_degrees = 270.0
	
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
		
func animation(road: Array) -> void:
	var tween = create_tween()
	for index in road:
		var spot = $BoardCenter/PuzzleGrid.global_position + grid_cells[index].position + Vector2(30,30)
		tween.tween_property(start_point, "global_position", spot, 0.4)
