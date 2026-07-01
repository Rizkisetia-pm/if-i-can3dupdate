# Kita gunakan class_name agar Godot mengenali ini sebagai cetakan dasar
class_name NpcDasar
extends CharacterBody3D

@export var nama_npc: String = "NPC Tanpa Nama"

# Node suara wajib ada di setiap NPC nanti
@onready var suara_vokal = $SuaraVokal

# Status apakah Elso ada di dalam zona interaksi
var player_di_dekat_npc: bool = false

func _physics_process(delta: float) -> void:
	# 1. Gravitasi dasar agar NPC selalu menapak di tanah
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	move_and_slide()

# 2. Fungsi memutar suara (bisa menerima kaset audio yang berbeda-beda)
func putar_suara_vokal(audio_baru: AudioStream = null) -> void:
	if suara_vokal:
		if audio_baru != null:
			suara_vokal.stream = audio_baru
		if not suara_vokal.playing:
			suara_vokal.play()

# 3. Deteksi Elso masuk zona ngobrol
func _on_interaction_area_body_entered(body: Node3D) -> void:
	# Pastikan nama "CharacterBody3D" ini sama persis dengan nama node Elso kamu
	if body.name == "CharacterBody3D": 
		player_di_dekat_npc = true

# 4. Deteksi Elso keluar zona ngobrol
func _on_interaction_area_body_exited(body: Node3D) -> void:
	if body.name == "CharacterBody3D":
		player_di_dekat_npc = false
		# Jaga-jaga: tutup dialog kalau Elso tiba-tiba kabur di tengah obrolan
		if DialogManager.sedang_aktif:
			DialogManager.tutup_dialog()
