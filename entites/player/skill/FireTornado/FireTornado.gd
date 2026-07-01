extends Area2D

@export var duration: float = 4.0        # Total waktu hidup tornado (4 detik)
@export var move_distance: float = 150.0 # Jarak maju (dalam pixel)
@export var move_duration: float = 1.0   # Waktu untuk bergerak maju sebelum akhirnya diam

var direction: int = 1 # Akan diatur oleh player.gd (1 kanan, -1 kiri)

func _ready():
	# 1. Buat Tween untuk menggerakkan tornado sejauh move_distance
	var tween = create_tween()
	
	# Hitung target posisi X (posisi awal + (jarak * arah))
	var target_x = global_position.x + (move_distance * direction)
	
	# Gerakkan (animasikan) posisi X ke target_x dalam waktu move_duration
	# Transisi ini akan otomatis berhenti setelah 1 detik, dan tornado akan diam di tempat
	tween.tween_property(self, "global_position:x", target_x, move_duration)

	# 2. Timer penghancur otomatis setelah durasi total (4 detik) habis
	await get_tree().create_timer(duration).timeout
	queue_free()
