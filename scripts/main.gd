extends Control

var selected_tile: TextureButton = null

@onready var tile_buttons = [
	$TileTray/StraightButton,
	$TileTray/BendButton,
	$TileTray/TButton,
	$TileTray/CrossButton,
	$TileTray/BridgeButton
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for button in tile_buttons:
		button.pressed.connect(_on_tile_pressed.bind(button))


func _on_tile_pressed(button: TextureButton) -> void:
	if selected_tile != null:
		selected_tile.self_modulate = Color.WHITE

	selected_tile = button
	selected_tile.self_modulate = Color.YELLOW

	print("Selected tile: ", selected_tile.name)
