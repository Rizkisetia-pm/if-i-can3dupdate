# Di GhostEffect.gd
extends Sprite2D

func _ready():
	# Warna bayangan (putih kebiruan agar keren)
	modulate = Color(0.5, 0.8, 1.0, 0.6) # Merah, Hijau, Biru, Alpha(transparansi)
	
	# Buat Tween untuk memudarkan (fade out)
	var tween = create_tween()
	
	# Pudarkan transparansi (alpha) dari 0.6 ke 0 dalam 0.3 detik
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	
	# Hancurkan node ini otomatis setelah memudar selesai
	tween.finished.connect(queue_free)
