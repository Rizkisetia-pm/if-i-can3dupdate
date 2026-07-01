extends Node3D

@export var anemy_scene: PackedScene
@export var max_musuh: int = 15 # Tentukan batas maksimal musuh di sini!
var daftar_titik = []

func _ready():
	for anak in get_children():
		if anak is Marker3D:
			daftar_titik.append(anak)

func cetak_musuh():
	# 1. HITUNG JUMLAH MUSUH YANG SEKARANG LAGI HIDUP DI ARENA
	var jumlah_musuh_aktif = get_tree().get_nodes_in_group("geng_musuh").size()
	
	# 2. JIKA SUDAH MENYENTUH BATAS MAKSIMAL, BATALKAN SPAWN (Laptop Aman!)
	if jumlah_musuh_aktif >= max_musuh:
		return
		
	# Batasan keamanan standar
	if anemy_scene == null or daftar_titik.is_empty():
		return
		
	# Proses pemanggilan musuh seperti biasa
	var musuh_baru = anemy_scene.instantiate()
	var titik_acak = daftar_titik.pick_random()
	get_tree().current_scene.add_child(musuh_baru)
	musuh_baru.global_position = titik_acak.global_position
	
