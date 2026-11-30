extends TextureButton
class_name VolumeButton

## Cycles the Master bus volume on click: mute -> min -> med -> max -> mute...

## one icon per level, same order as volumes
@export var icons : Array[Texture2D]
## linear volume (0..1) per level, same order as icons
@export var volumes : Array[float] = [0.0, 0.25, 0.6, 1.0]

## static, so the chosen level survives scene changes (menu -> game and back)
static var _volume_level : int = -1

func _ready() -> void:
	if icons.size() != volumes.size():
		push_error("VolumeButton: icons and volumes should have the same size")
	# first time start from medium volume
	if _volume_level < 0:
		_volume_level = volumes.size() - 2
	# register to event
	pressed.connect(_on_pressed)
	# set default value
	_apply()


func _on_pressed() -> void:
	# go to next level, or back to mute
	_volume_level = (_volume_level + 1) % volumes.size()
	_apply()


func _apply() -> void:
	var vol: float = volumes[_volume_level]
	var icon: Texture2D = icons[_volume_level]
	AudioServer.set_bus_mute(0, vol <= 0.0) # if volume is 0, set mute. Else, set unmute
	AudioServer.set_bus_volume_linear(0, vol) # set volume
	texture_normal = icon # set icon
