extends HBoxContainer

const VOLUME_ICON = preload("res://assets/ui/volume.png")
const MUTE_ICON = preload("res://assets/ui/volume-mute.png")


func _ready():
	$VolumeSlider.value = Global.music_volume * 100
	show_icon()


func show_icon():
	if Global.music_enabled:
		$Mute.icon = VOLUME_ICON
	else:
		$Mute.icon = MUTE_ICON


func _on_mute_pressed():
	Global.set_music_enabled(not Global.music_enabled)
	show_icon()


func _on_volume_slider_value_changed(value):
	Global.set_music_volume(value)
