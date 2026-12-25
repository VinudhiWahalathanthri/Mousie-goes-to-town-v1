extends Control

const NEXT_SCENE = "res://scenes/main.tscn"

var dialogue = [
	{
		"name": "Narrator",
		"text": "Once upon a time, in a little village surrounded by green hills, golden fields and blooming flowers, lived a little Country Mouse.",
		"bg": "res://assets/story/bg1.jpg",
		"mousie": true,
		"mousie_pose": "res://assets/story/farming.png"
	},
	{
		"name": "Narrator",
		"text": "His days were filled with sunshine, fresh berries, and the gentle sounds of birds singing."
	},

	{
		"name": "Narrator",
		"text": "One lovely morning, Country Mouse discovered a little envelope waiting outside his door.",
		"fade": true
	},
	{
		"name": "Town Mouse",
		"text": "Dear Country Mouse, I hope you're doing well! It's been ages since we last played together."
	},
	{
		"name": "Country Mouse",
		"text": "Oh, how wonderful! I must go visit him!"
	},

	{
		"name": "Narrator",
		"text": "Country Mouse quickly packed his tiny backpack, grabbed his favourite cheese sandwich and found his old village map.",
		"fade": true,
		"mousie_pose": "res://assets/story/map.png"
	},

	{
		"name": "Country Mouse",
		"text": "Alrighty! Let's find our way to town!",
		"fade": true,
		"mousie_pose": "res://assets/story/cheese.png"
	}
]

@onready var background: TextureRect = $Background
@onready var mousie: TextureRect = $Mousie
@onready var name_label: Label = $DialogueBox/NameLabel
@onready var text_label: Label = $DialogueBox/TextLabel
@onready var color_rect: ColorRect = $ColorRect

var current_line = 0
var typing: Tween
var busy = false


func _ready():
	color_rect.show()
	color_rect.modulate.a = 0.0
	show_dialogue()


func _input(event):
	var clicked = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("ui_accept"):
		next_line()


func next_line():
	if busy:
		return

	# Still typing? Show the whole line first.
	if text_label.visible_ratio < 1.0:
		typing.kill()
		text_label.visible_ratio = 1.0
		return

	current_line += 1

	if current_line >= dialogue.size():
		finish_story()
		return

	show_dialogue()


func show_dialogue():
	var line = dialogue[current_line]
	var speaker = line["name"]

	if line.get("fade", false):
		await fade_and_change(line)
	else:
		change_pictures(line)

	name_label.text = "" if speaker == "Narrator" else speaker
	text_label.text = line["text"]
	text_label.visible_ratio = 0.0

	typing = create_tween()
	typing.tween_property(text_label, "visible_ratio", 1.0, line["text"].length() * 0.03)


func change_pictures(line):
	if line.has("bg"):
		background.texture = load(line["bg"])
	if line.has("mousie"):
		mousie.visible = line["mousie"]
	if line.has("mousie_pose"):
		mousie.texture = load(line["mousie_pose"])


func fade_to(alpha, time):
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", alpha, time)
	await tween.finished


func fade_and_change(line):
	busy = true
	await fade_to(1.0, 0.8)

	change_pictures(line)
	name_label.text = ""
	text_label.text = ""

	await fade_to(0.0, 0.8)
	busy = false


func finish_story():
	busy = true
	await fade_to(1.0, 1.2)
	get_tree().change_scene_to_file(NEXT_SCENE)
