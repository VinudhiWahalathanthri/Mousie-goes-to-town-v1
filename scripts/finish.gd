
extends Control

const BACKGROUNDS = [
	preload("res://assets/story/fbg1.jpg"),
	preload("res://assets/story/fbg2.jpg"),
	preload("res://assets/story/fbg3.jpg"),
]

var dialogue = [
	{
		"text": "Country mouse finally put together the roads and reached the town at last!",
		"mousie": true,
		"mousie2": false,
		"background":0
	},
	{
		"text": "Town Mouse was waving at him from afar!",
		"mousie": true,
		"mousie2": true,
		"background":0
	},
	{
		"text": "The two lil friends were so glad they finally met after ages and enjoyed every moment they spent together.",
		"mousie": true,
		"mousie2": true,
		"background":0
	},
	{
		"text": "They even decorated a beautiful Christmas tree at Town Mousies little house!",
		"mousie": false,
		"mousie2": false,
		"tree": true,
		"background":1
	},
	{
		"text": "Later, they went on a wonderful cheese tour and met a young man who loved cheese even more than they did!",
		"tree":false,
		"zach": true,
		"background":2
	},
	{
		"text": "Country Mouse had the best time with his dear friend, Town Mouse.",
		"mousie": true,
		"mousie2": true
	},
	{
		"text": "Thank you for playing!",
		"mousie": true,
		"mousie2": true
	},
	{
		"text": "The End.",
		"mousie": true,
		"mousie2": true
	}
]

@onready var background: TextureRect = $Background
@onready var mousie: TextureRect = $Mousie
@onready var mousie2: TextureRect = $Mousie2
@onready var tree: TextureRect = $ChristmasTree
@onready var zach: TextureRect = $Zach

@onready var name_label = $DialogueBox/NameLabel
@onready var text_label = $DialogueBox/TextLabel

var current_line = 0
var typing

func _ready():
	name_label.text = ""
	showdialog()


func _input(event):
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		next_line()


func next_line():
	if text_label.visible_ratio < 1:
		typing.kill()
		text_label.visible_ratio = 1
		return
	if current_line < dialogue.size() - 1:
		current_line += 1
		showdialog()
		
func showdialog():
	var line = dialogue[current_line]

	mousie.visible = line.get("mousie", false)
	mousie2.visible = line.get("mousie2", false)
	tree.visible = line.get("tree", false)
	zach.visible = line.get("zach", false)
	if line.has("background"):
		background.texture = BACKGROUNDS[line["background"]]

	text_label.text = line["text"]
	text_label.visible_ratio = 0

	typing = create_tween()
	typing.tween_property(text_label, "visible_ratio", 1.0, line["text"].length() * 0.03)
