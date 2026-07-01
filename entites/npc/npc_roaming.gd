extends NpcDasar # Tetap mewarisi sifat dasar

@export var kecepatan_jalan: float = 1.5
var sedang_jalan: bool = false

func _physics_process(delta: float) -> void:
	# Panggil fungsi gravitasi dari NpcDasar (super())
	# Kita panggil super() agar logika gravitasi induk tetap jalan
	super._physics_process(delta) 
	
	# Logika pergerakan
	if sedang_jalan:
		# Bergerak maju sesuai arah hadap
		velocity.x = -transform.basis.z.x * kecepatan_jalan
		velocity.z = -transform.basis.z.z * kecepatan_jalan
	else:
		velocity.x = 0
		velocity.z = 0
	
	move_and_slide()

# Fungsi otomatis dari signal Timer
func _on_timer_gerak_timeout() -> void:
	sedang_jalan = !sedang_jalan # Toggle antara jalan atau diam
	
	if sedang_jalan:
		# Kalau mulai jalan, putar badan ke arah acak
		rotation.y = randf_range(0, TAU) # TAU itu 360 derajat dalam radian
		$TimerGerak.wait_time = randf_range(2.0, 4.0) # Durasi jalan acak
	else:
		# Kalau berhenti, diam sebentar
		$TimerGerak.wait_time = randf_range(1.0, 3.0) # Durasi diam acak
		
	$TimerGerak.start()
