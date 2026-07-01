extends Node3D

@export var target: Node3D 
@export var follow_speed: float = 15.0 
@export var mouse_sensitivity: float = 0.003

@onready var spring_arm = $SpringArm3D

func _ready() -> void:
	# Mengunci dan menyembunyikan cursor mouse ke tengah layar ala GTA
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta: float) -> void:
	if target != null:
		var target_pos = target.global_position + Vector3(0, 1.5, 0)
		global_position = global_position.lerp(target_pos, follow_speed * delta)

func _input(event: InputEvent) -> void:
	# Tombol darurat: Tekan ESC untuk memunculkan cursor mouse lagi (biar bisa close game)
	if Input.is_action_just_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Jika mouse digeser (TIDAK PERLU tahan klik kanan lagi)
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		
		# Putar Kiri/Kanan
		rotate_y(-event.relative.x * mouse_sensitivity)
		
		# Putar Atas/Bawah
		spring_arm.rotate_x(event.relative.y * mouse_sensitivity)
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, deg_to_rad(-75), deg_to_rad(30))
