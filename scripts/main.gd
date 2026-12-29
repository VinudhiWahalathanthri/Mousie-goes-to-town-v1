
extends Control


const GRASS = preload("res://assets/game/grass.png")
const ROAD_END = preload("res://assets/game/road-end.png")
const ROCK = preload("res://assets/game/rock.png")
const CELL = preload("res://scenes/cell.tscn")

const STAR_FILLED = preload("res://assets/ui/star-filled.png")
const STAR_OUTLINE = preload("res://assets/ui/star-outline.png")

@onready var level: Label = $HUD/Level
@onready var time_label: Label = $HUD/TimeRow/TimeLabel

@onready var win_panel: Panel = $WinPanel

@onready var hud_stars = $HUD/Stars.get_children()
@onready var win_stars = $WinPanel/WinStars.get_children()

@onready var next_button: Button = $WinPanel/NextButton

const BACKGROUNDS = [
	preload("res://assets/story/bg2.jpg"),
	preload("res://assets/story/bg2.jpg"),
	preload("res://assets/story/bg4.jpg"),
	preload("res://assets/story/bg4.jpg"),
	preload("res://assets/story/bg3.jpg"),
	preload("res://assets/story/bg3.jpg")
]

const NORTH = 1
const EAST = 2
const SOUTH = 4
const WEST = 8

const OPPOSITE = {
	NORTH: SOUTH,
	EAST: WEST,
	SOUTH: NORTH,
	WEST: EAST
}

const DIRECTIONS = {
	NORTH: Vector2i(0, -1),
	EAST: Vector2i(1, 0),
	SOUTH: Vector2i(0, 1),
	WEST: Vector2i(-1, 0)
}

const LEVELS = [
	# 1. Around the rock
	["...", ".R.", "MRT"],
	# 2. The long way round
	["....", ".R..", "..R.", "RT.M"],
	# 3. Big loop
	[".....", ".RRR.", ".R...", ".R..R", "MR.T."],
	# 4. Split paths
	["..R..", ".R...", ".R.R.", "...RT", "MR..."],
	# 5. Spiral to the middle
	["......", ".RRRR.", ".R....", ".R.TR.", ".R.RR.", "MR...."],
	# 6. The maze
	["...R..", ".R...R", ".R.R..", ".R.RR.", ".R....", "MR.RTR"]
]

static var current_level = 0

const TILE_ROADS = {
	"StraightButton": 10,
	"BendButton": 3,
	"TButton": 7,
	"CrossButton": 15,
	"BridgeButton": 10
}

@onready var grid = $BoardCenter/PuzzleGrid
@onready var start_point = $StartCell
@onready var end_point = $EndCell

@onready var tile_buttons = [
	$TileTray/StraightButton,
	$TileTray/BendButton,
	$TileTray/TButton,
	$TileTray/CrossButton,
	$TileTray/BridgeButton
]



var grid_size = 3
var start_cell = 0
var end_cell = 0

var grid_cells = []
var paths = {}

var selected_tile: TextureButton = null
var selected_rotation = 0.0

var level_complete = false
var time = 0.0

func _ready():
	setup_tile_buttons()
	make_level()
	
	level.text = "Level " + str(current_level + 1)
	$Background.texture = BACKGROUNDS[current_level]

	await get_tree().process_frame

	place_road_end(start_cell)
	place_road_end(end_cell)

	put_on_cell(start_point, start_cell)
	put_on_cell(end_point, end_cell)


func setup_tile_buttons():
	for button in tile_buttons:
		button.pivot_offset = button.custom_minimum_size / 2
		button.pressed.connect(_on_tile_pressed.bind(button))


func _on_tile_pressed(button):
	if selected_tile == button:
		selected_rotation = (selected_rotation + 90) % 360
	else:
		if selected_tile:
			selected_tile.self_modulate = Color.WHITE
			selected_tile.rotation_degrees = 0

		selected_tile = button
		selected_rotation = 0

	selected_tile.self_modulate = Color.YELLOW
	selected_tile.rotation_degrees = selected_rotation


func _on_cell_clicked(event, cell):
	if level_complete:
		return

	if cell.texture == ROAD_END or cell.texture == ROCK:
		return

	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return

	if selected_tile:
		place_tile(cell)
	elif cell.texture != GRASS:
		rotate_tile(cell)


func place_tile(cell):
	cell.texture = selected_tile.texture_normal
	cell.rotation_degrees = selected_rotation

	selected_tile.self_modulate = Color.WHITE
	selected_tile.rotation_degrees = 0

	selected_tile = null
	selected_rotation = 0

	check_road()


func rotate_tile(cell):
	cell.rotation_degrees = roundi(cell.rotation_degrees + 90) % 360
	check_road()


func get_cell_roads(cell):
	var roads = 0

	if cell.texture == ROAD_END:
		roads = EAST
	else:
		for button in tile_buttons:
			if cell.texture == button.texture_normal:
				roads = TILE_ROADS[button.name]
				break

	var turns = roundi(cell.rotation_degrees / 90)

	for i in range(turns):
		roads = ((roads << 1) | (roads >> 3)) & 15

	return roads


func is_tile(cell):
	if cell.texture == ROAD_END:
		return true

	for button in tile_buttons:
		if cell.texture == button.texture_normal:
			return true

	return false


func find_road():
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
			if not roads & direction:
				continue

			var offset = DIRECTIONS[direction]

			var row = int(index / grid_size) + offset.y
			var col = index % grid_size + offset.x

			if row < 0 or row >= grid_size:
				continue

			if col < 0 or col >= grid_size:
				continue

			var next_index = row * grid_size + col
			var next_roads = get_cell_roads(grid_cells[next_index])

			if next_roads & OPPOSITE[direction]:
				if not next_index in visited:
					to_visit.append(next_index)

				if not paths.has(next_index):
					paths[next_index] = paths[index] + [next_index]

	return visited


func check_road():
	var road = find_road()

	if end_cell in road:
		level_complete = true
		animate_road(paths[end_cell])


func make_level():
	var map = LEVELS[current_level]

	grid_size = map.size()
	grid.columns = grid_size

	var cell_size = 552 / grid_size - 4

	for letter in "".join(map):
		var cell = CELL.instantiate()

		cell.custom_minimum_size = Vector2(cell_size, cell_size)
		cell.pivot_offset = cell.custom_minimum_size / 2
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


func place_road_end(index):
	grid_cells[index].texture = ROAD_END
	grid_cells[index].rotation_degrees = 270


func animate_road(road):
	var tween = create_tween()

	for index in road:
		tween.tween_property(
			start_point,
			"global_position",
			get_spot(index, start_point),
			0.4
		)

	await tween.finished
	show_win()


func get_spot(index, picture):
	var cell = grid_cells[index]

	return grid.global_position + cell.position + (cell.size - picture.size) / 2


func put_on_cell(picture, index):
	picture.size = grid_cells[index].size * 0.7
	picture.global_position = get_spot(index, picture)

func nextLevel():
	current_level = (current_level + 1) % LEVELS.size()
	get_tree().reload_current_scene()


func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()


func get_stars():
	if time < 100:
		return 3
	elif time < 200:
		return 2
	else:
		return 1

func show_win():
	win_panel.show()
	win_panel.scale = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(win_panel, "scale", Vector2.ONE, 0.4)
	for i in get_stars():
		win_stars[i].texture = STAR_FILLED
		await get_tree().create_timer(0.3).timeout


func _on_restart_button_pressed():
	get_tree().reload_current_scene()
	


func _process(delta):
	if level_complete:
		return
		
	time += delta
	var remaining = 300 - int(time)
	var minutes = remaining / 60
	var secounds = remaining % 60
	time_label.text = "%02d:%02d" % [minutes, secounds]
	for i in 3:
		if i < get_stars():
			hud_stars[i].texture = STAR_FILLED
		else:
			hud_stars[i].texture = STAR_OUTLINE


func _on_next_button_pressed() -> void:
	nextLevel()
