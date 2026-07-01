extends Area2D

@export var speed: float = 400.0
var direction: int = 1 # 1 untuk kanan, -1 untuk kiri

func _ready():
	# Hancurkan otomatis setelah 2 detik agar tidak membuat game lag (memori penuh)
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _process(delta):
	# Gerakkan bola api setiap frame
	position.x += speed * direction * delta

# OPSIONAL: Hubungkan sinyal area_entered dari Node Fireball ini di Inspector
func _on_area_entered(area):
	# Jika mengenai sesuatu (Hurtbox musuh), bola api hancur setelah memberikan damage
	# (Damage-nya sendiri sudah diurus otomatis oleh HitboxComponent di dalamnya)
	queue_free()
