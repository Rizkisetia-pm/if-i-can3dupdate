extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var hp = 5 # Nyawa maksimal Elso
var is_invincible = false # Status kebal Elso
var is_dead = false
@onready var anim_tree = $AnimationTree
@onready var anim_state = anim_tree.get("parameters/playback")
@onready var elso_model = $elso
@onready var sword_swing_player = $SwordSwingPlayer
@onready var sword_hit_player = $SwordHitPlayer

# sword_trail SUDAH DIHAPUS DARI SINI
@onready var hitbox = $elso/GeneralSkeleton/BoneAttachment3D/blade_fbx/HitBoxArea

func _physics_process(delta: float) -> void:
	# Add the gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# --- TAMBAHAN BARU: KUNCI KENDALI KALAU MATI ---
	if is_dead:
		# Rem mendadak agar mayat Elso tidak meluncur
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		move_and_slide()
		return # PENTING: return akan menghentikan kode di sini. Kode jalan & serang di bawahnya tidak akan dibaca Godot.
	# -----------------------------------------------

	# 1. Cek Status: Elso lagi nyerang gak?
	var current_anim = anim_state.get_current_node()
	var is_attacking = (current_anim == "basic_attack" or current_anim == "attack_1")

	# 2. Tombol Serangan (Hanya bisa ditekan kalau lagi di tanah & gak lagi nyerang)
	if Input.is_action_just_pressed("basic_attack") and not is_attacking and is_on_floor():
		anim_state.travel("basic_attack")
		is_attacking = true

	# 3. Logika Jalan, Lompat & Putar Badan (Hanya berfungsi kalau TIDAK menyerang)
	if not is_attacking:
		hitbox.monitoring = false # MATIKAN pedang saat diam/jalan
		
		# Handle jump
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		
		var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			# --- ILMU HITAM GTA: SAMAKAN KOMPAS ELSO DENGAN KAMERA ---
		# 1. Cari kamera yang sedang aktif di layar
		var kamera = get_viewport().get_camera_3d()
		var arah_kamera_y = 0.0
		
		# 2. Catat sudut putaran Y (Kiri/Kanan) dari kamera tersebut
		if kamera != null:
			arah_kamera_y = kamera.global_transform.basis.get_euler().y
			
		# 3. Putar vektor arah jalan Elso agar persis dengan arah pandangan kamera
		var direction = Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, arah_kamera_y).normalized()
		# ----------------------------------------------------------

		# KALAU ELSO SEDANG MENEKAN TOMBOL JALAN
		if direction: 
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			
			# Putar badan menghadap arah jalan
			var target_angle = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_angle, 10.0 * delta)
			
		# KALAU TOMBOL DILEPAS (ELSO DIAM)
		else: 
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)

			# Ganti animasi jalan/diam
		var horizontal_speed = Vector2(velocity.x, velocity.z).length()
		if horizontal_speed > 0.1:
			anim_state.travel("walk")
		else:
			anim_state.travel("idle")
				
	else:
		hitbox.monitoring = true # AKTIFKAN pedang saat menebas
		# Rem mendadak kalau lagi nyerang biar Elso gak meluncur
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		

	move_and_slide()

func _on_hit_box_area_body_entered(body: Node3D) -> void:
	# Pelacak untuk memastikan pedang bekerja
	print("Pedang Elso menyentuh: ", body.name) 
	
	# Cek apakah objek yang tersentuh pedang punya fungsi "take_damage"
	if body.has_method("take_damage"):
		sword_hit_player.play()
		# 1. Beri damage dan dorong Dummy
		body.take_damage(1, global_position) 
		
		# --- 2. MULAI EFEK HIT STOP ---
		# Perlambat laju waktu game menjadi 10% (nyaris berhenti)
		Engine.time_scale = 0.1 
		
		# Tunggu selama 0.05 detik di dunia nyata
		# (Parameter ke-4 'true' sangat penting agar Timer ini tidak ikut melambat!)
		await get_tree().create_timer(0.05, true, false, true).timeout 
		
		# Kembalikan laju waktu ke 100% (normal)
		Engine.time_scale = 1.0 
		# --- SELESAI EFEK HIT STOP ---
		
func _ready() -> void:
	# Beri tahu HUD berapa HP maksimal Elso di awal game
	HUD.setel_hp_maksimal(hp)
	
# Fungsi agar Elso bisa menerima damage
func take_damage(amount: int) -> void:
	# Kalau sedang kebal ATAU sudah mati, abaikan damage
	if is_invincible or is_dead:
		return 

	hp -= amount
	HUD.update_hp(hp)
	
	# --- LOGIKA GAME OVER ---
	if hp <= 0:
		is_dead = true
		print("GAME OVER! Elso Tumbang.")
		
		# --- TAMBAHAN BARU: PANGGIL UI KALAH ---
		HUD.munculkan_game_over()
		
		elso_model.rotation.x = deg_to_rad(-90)
		
		# Tunggu 3 detik biar pemain merenungi kekalahannya sebelum restart
		await get_tree().create_timer(3.0).timeout 
		get_tree().reload_current_scene() 
		return 
	# ------------------------
		
	# Mulai efek kebal (I-Frames) jika belum mati
	is_invincible = true 
	for i in range(5):
		elso_model.visible = false 
		await get_tree().create_timer(0.1).timeout 
		elso_model.visible = true 
		await get_tree().create_timer(0.1).timeout 
		
	is_invincible = false
	
# Fungsi untuk menyembuhkan Elso (Panggil dari GameManager)
func heal(amount: int) -> void:
	if is_dead:
		return
		
	hp += amount
	# Batasi agar HP Elso tidak melebihi nyawa maksimalnya
	if hp > 5: 
		hp = 5
		
	HUD.update_hp(hp) # Update tampilan HP Bar di layar
	print("Elso meminum Potion! HP sekarang: ", hp)
