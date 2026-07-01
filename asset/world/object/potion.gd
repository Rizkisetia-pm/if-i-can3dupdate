extends Area3D

@export var heal_amount: int = 2 # Jumlah HP yang dipulihkan

func _ready() -> void:
	# Hubungkan sinyal benturan secara otomatis lewat kode biar praktis
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	# Cek apakah yang menabrak potion adalah Elso
	if body.name == "CharacterBody3D":
		if body.has_method("heal"):
			body.heal(heal_amount) # Sembuhkan Elso
			queue_free() # Hancurkan item potion setelah diambil
