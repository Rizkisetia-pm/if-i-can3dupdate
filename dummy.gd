extends CharacterBody3D # Sudah sesuai permintaan

var health = 3
var knockback_strength = 6.0

# 1. Tambahkan ID Misi (Ini agar Dummy tahu dia lapor ke quest mana)
@export var quest_id: String = "misi_awal" 

@export var potion_scene: PackedScene
var target_player: Node3D = null 
@onready var nav_agent = $NavigationAgent3D
var speed = 2.0
var can_attack = true 
var attack_cooldown = 1.5 

@onready var mesh = $MeshInstance3D
var flash_material = StandardMaterial3D.new()

func _ready() -> void:
	flash_material.albedo_color = Color.RED
	flash_material.emission_enabled = true
	flash_material.emission = Color.RED
	await get_tree().physics_frame

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if target_player != null:
		nav_agent.target_position = target_player.global_position
		var next_path_pos = nav_agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_pos)
		direction.y = 0 
		
		if direction.length() > 0.01:
			direction = direction.normalized()
			velocity.x = move_toward(velocity.x, direction.x * speed, 10.0 * delta)
			velocity.z = move_toward(velocity.z, direction.z * speed, 10.0 * delta)
			var target_angle = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_angle, 5.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0, 10.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, 15.0 * delta)
		velocity.z = move_toward(velocity.z, 0, 15.0 * delta)
	
	move_and_slide()

func take_damage(amount: int, attacker_pos: Vector3) -> void:
	health -= amount
	var push_direction = attacker_pos.direction_to(global_position)
	push_direction.y = 0 
	push_direction = push_direction.normalized()
	velocity = push_direction * knockback_strength
	
	mesh.material_override = flash_material 
	await get_tree().create_timer(0.1).timeout 
	if is_instance_valid(mesh):
		mesh.material_override = null
		
	if health <= 0:
		print("Dummy Hancur!")
		# --- PERBAIKAN DI SINI ---
		# Sekarang kita kirim quest_id agar QuestManager tahu misi mana yang bertambah
		QuestManager.tambah_kill(quest_id) 
		
		if potion_scene:
			var ramuan = potion_scene.instantiate()
			get_tree().current_scene.add_child(ramuan)
			ramuan.global_position = global_position 
		queue_free()

func _on_aggro_area_body_entered(body: Node3D) -> void:
	if body.name == "CharacterBody3D": 
		target_player = body 

func _on_aggro_area_body_exited(body: Node3D) -> void:
	if body == target_player:
		target_player = null 

func _on_damage_area_body_entered(body: Node3D) -> void:
	if body.name == "CharacterBody3D" and can_attack: 
		if body.has_method("take_damage"):
			body.take_damage(1) 
			can_attack = false 
			await get_tree().create_timer(attack_cooldown).timeout 
			can_attack = true
