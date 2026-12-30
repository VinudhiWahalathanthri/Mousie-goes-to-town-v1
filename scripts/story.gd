extends Control

const NEXT_SCENE = "res://scenes/main.tscn"
const ART = "res://assets/story/"


var dialogue = [

	{
		"name": "Narrator", 
		"text": "In a little village surrounded by green hills lived a cheerful Country Mouse.", 
		"bg": "bg1.jpg",
		"pose": "mousie-farming.png"
		},
	{
		"name": "Narrator", 
		"text": "He loved his peaceful farm, but he missed his best friend more, Town Mouse.", 
		"bg": "bg2.jpg", 
		"pose": "tmouse.png"
		},
	{
		"name": "Narrator", 
		"text": "One morning, he found a little letter outside his door.", 
		"bg": "bg4.jpg", 
		"pose": "mousie-house.png"
		},
	{
		"name": "Town Mouse", 
		"text": "Dear Country Mouse, it's been ages mann! Why don't you come visit me in town?", 
		"pose": "letter.png"
		},
	{
		"name": "Town Mouse", 
		"text": "We can roam around, eat cheese and have lots of fun! I hope you to see you soon :D ~"
		},
	{
		"name": "Country Mouse", 
		"text": "Oh, how wonderful! I must go!", 
		"pose": "mousie-happy.png"
		},

	{
		"name": "Narrator", 
		"text": "Country Mouse packed his little backpack and took out his old village map.", 
		"bg": "bg1.jpg", 
		"pose": "mousie-map.png"
		},
	{
		"name": "Narrator", 
		"text": "Oh dear! The roads on his map were all mixed up!"
		},
	{
		"name": "Country Mouse",
		"text": "How will I find my way to town?"
		},
	{
		"name": "Country Mouse", 
		"text": "Maybe I can put the roads back together!"
		},

	{
		"name": "Narrator", 
		"text": "With his map and backpack ready, Country Mouse set off on his adventure.", 
		"bg": "bg4.jpg"},
	{
		"name": "Narrator", 
		"text": "Six little road puzzles stood between him and his best friend!"
		},
	{
		"name": "Country Mouse", 
		"text": "Let's find our way to town!", 
		"pose": "mousie-happy.png"},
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
	show_dialogue()


func _input(event):
	if event is InputEventMouseButton and $MusicControls.get_global_rect().has_point(event.position):
		return

	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		next_line()


func next_line():
	if busy:
		return

	if text_label.visible_ratio < 1:
		typing.kill()
		text_label.visible_ratio = 1
		return

	current_line += 1
	if current_line < dialogue.size():
		show_dialogue()
	else:
		busy = true
		await fade_to(1.0)
		get_tree().change_scene_to_file(NEXT_SCENE)


func show_dialogue():
	var line = dialogue[current_line]
	busy = true

	if line.has("bg"):
		await fade_to(1.0)
		background.texture = load(ART + line["bg"])
	if line.has("pose"):
		mousie.texture = load(ART + line["pose"])

	name_label.text = "" if line["name"] == "Narrator" else line["name"]
	text_label.text = line["text"]
	text_label.visible_ratio = 0

	if line.has("bg"):
		await fade_to(0.0)
	busy = false

	typing = create_tween()
	typing.tween_property(text_label, "visible_ratio", 1.0, line["text"].length() * 0.03)


func fade_to(alpha):
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", alpha, 0.6)
	await tween.finished
