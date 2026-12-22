extends Control

var selected_tile: TextureButton = null

@onready var tile_buttons = [
	$TileTray/StraightButton,
	$TileTray/BendButton,
	$TileTray/TButton,
	$TileTray/CrossButton,
	$TileTray/BridgeButton
]

@onready var grid_cells = [
	$BoardCenter/PuzzleGrid/Cell1,
	$BoardCenter/PuzzleGrid/Cell2,
	$BoardCenter/PuzzleGrid/Cell3,
	$BoardCenter/PuzzleGrid/Cell4,
	$BoardCenter/PuzzleGrid/Cell5,
	$BoardCenter/PuzzleGrid/Cell6,
	$BoardCenter/PuzzleGrid/Cell7,
	$BoardCenter/PuzzleGrid/Cell8,
	$BoardCenter/PuzzleGrid/Cell9,
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for button in tile_buttons:
		button.pressed.connect(_on_tile_pressed.bind(button))
		
	for cell in  grid_cells:
		cell.gui_input.connect(_on_cell_clicked.bind(cell))


func _on_tile_pressed(button: TextureButton) -> void:
	if selected_tile != null:
		selected_tile.self_modulate = Color.WHITE

	selected_tile = button
	selected_tile.self_modulate = Color.YELLOW

	print("Selected tile: ", selected_tile.name)
	
func _on_cell_clicked(event: InputEvent, cell:TextureRect):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if selected_tile != null:
				cell.texture = selected_tile.texture_normal
				print("Tile placed in: ", cell.name)
