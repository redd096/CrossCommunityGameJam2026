extends AudioStreamPlayer
class_name SingletonMusic

func _ready() -> void:
	Singleton.check_instance(self)